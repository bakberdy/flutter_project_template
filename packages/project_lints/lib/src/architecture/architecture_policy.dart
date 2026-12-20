import 'dart:io';

import 'package:path/path.dart' as p;
import 'package:project_lints/src/architecture/architecture_config.dart';

typedef ArchitecturePolicyResolver = ArchitecturePolicy? Function(
  String filePath,
);

class ArchitecturePolicy {
  ArchitecturePolicy({
    required this.repositoryRoot,
    required this.config,
  }) : _moduleRoots = _buildModuleRoots(repositoryRoot, config),
       _allowedDependencies = _buildAllowedDependencies(config);

  final String repositoryRoot;
  final ArchitectureConfig config;
  final Map<String, String> _moduleRoots;
  final Map<String, Set<String>> _allowedDependencies;

  ModuleConfig? moduleForPath(String filePath) {
    final normalizedFile = p.normalize(p.absolute(filePath));
    for (final MapEntry(key: moduleName, value: moduleRoot)
        in _moduleRoots.entries) {
      if (normalizedFile == moduleRoot ||
          p.isWithin(moduleRoot, normalizedFile)) {
        return config.modules[moduleName];
      }
    }
    return null;
  }

  Set<String> allowedDependenciesFor(ModuleConfig module) =>
      _allowedDependencies[module.name] ?? const {};

  bool isDependencyAllowed(ModuleConfig module, String dependencyName) {
    if (!config.modules.containsKey(dependencyName)) return true;
    return dependencyName != module.name &&
        allowedDependenciesFor(module).contains(dependencyName);
  }

  String? featureForPath(ModuleConfig module, String filePath) {
    final moduleRoot = _moduleRoots[module.name];
    if (moduleRoot == null) return null;
    final relativePath = p.relative(
      p.normalize(p.absolute(filePath)),
      from: moduleRoot,
    );
    final segments = p.split(relativePath);
    if (segments.length < 5 ||
        segments[0] != 'lib' ||
        segments[1] != 'src' ||
        segments[2] != 'features') {
      return null;
    }
    return segments[3];
  }

  /// Where a file sits inside a feature: the feature and the path below the
  /// feature folder (`['domain', 'usecases', 'x.dart']`).
  FeatureLocation? featureLocationForPath(
    ModuleConfig module,
    String filePath,
  ) {
    final moduleRoot = _moduleRoots[module.name];
    if (moduleRoot == null) return null;
    final relativePath = p.relative(
      p.normalize(p.absolute(filePath)),
      from: moduleRoot,
    );
    final segments = p.split(relativePath);
    if (segments.length < 5 || segments[0] != 'lib') return null;
    return _featureLocation(segments.skip(1).toList());
  }

  /// Where an imported URI points inside a feature of [module], or null when
  /// it points outside the module's features.
  FeatureLocation? importedFeatureLocation({
    required ModuleConfig module,
    required String sourcePath,
    required String uri,
  }) {
    final parsedUri = Uri.tryParse(uri);
    if (parsedUri == null) return null;

    if (parsedUri.scheme == 'package') {
      if (parsedUri.pathSegments.isEmpty ||
          parsedUri.pathSegments.first != module.name) {
        return null;
      }
      return _featureLocation(parsedUri.pathSegments.skip(1).toList());
    }

    if (parsedUri.hasScheme) return null;
    final targetPath = p.normalize(
      p.join(p.dirname(sourcePath), parsedUri.path),
    );
    return featureLocationForPath(module, targetPath);
  }

  String? importedFeature({
    required ModuleConfig module,
    required String sourcePath,
    required String uri,
  }) {
    final parsedUri = Uri.tryParse(uri);
    if (parsedUri == null) return null;

    if (parsedUri.scheme == 'package') {
      if (parsedUri.pathSegments.isEmpty ||
          parsedUri.pathSegments.first != module.name) {
        return null;
      }
      final segments = parsedUri.pathSegments.skip(1).toList();
      if (segments.length < 4 ||
          segments[0] != 'src' ||
          segments[1] != 'features') {
        return null;
      }
      return segments[2];
    }

    if (parsedUri.hasScheme) return null;
    final targetPath = p.normalize(
      p.join(p.dirname(sourcePath), parsedUri.path),
    );
    return featureForPath(module, targetPath);
  }
}

/// A file inside `lib/src/features/<feature>/`.
class FeatureLocation {
  const FeatureLocation({required this.feature, required this.path});

  final String feature;

  /// The path segments below the feature folder.
  final List<String> path;

  /// The layer folder (`data`, `domain`, `presentation`), or null for a file
  /// directly in the feature folder.
  String? get layer => path.length > 1 ? path.first : null;

  /// Whether this is the feature's public file of [layer]:
  /// `<layer>/<feature>_<layer>.dart`.
  bool isLayerFile(String layer) =>
      path.length == 2 &&
      path[0] == layer &&
      path[1] == '${feature}_$layer.dart';
}

FeatureLocation? _featureLocation(List<String> segmentsBelowLib) {
  if (segmentsBelowLib.length < 4 ||
      segmentsBelowLib[0] != 'src' ||
      segmentsBelowLib[1] != 'features') {
    return null;
  }
  return FeatureLocation(
    feature: segmentsBelowLib[2],
    path: List.unmodifiable(segmentsBelowLib.skip(3)),
  );
}

class ArchitecturePolicyLoader {
  final Map<String, String?> _configPathByDirectory = {};
  final Map<String, ({DateTime modifiedAt, ArchitecturePolicy? policy})>
  _policyByConfigPath = {};

  ArchitecturePolicy? resolve(String filePath) {
    try {
      final visitedDirectories = <String>[];
      var directory = Directory(
        p.normalize(p.dirname(p.absolute(filePath))),
      );
      while (true) {
        final directoryPath = directory.path;
        if (_configPathByDirectory.containsKey(directoryPath)) {
          final cachedConfigPath = _configPathByDirectory[directoryPath];
          if (cachedConfigPath == null) {
            _cacheDirectories(visitedDirectories, null);
            return null;
          }

          final cachedConfigFile = File(cachedConfigPath);
          if (cachedConfigFile.existsSync()) {
            _cacheDirectories(visitedDirectories, cachedConfigPath);
            return _load(
              cachedConfigFile,
              cachedConfigFile.parent.path,
            );
          }
          _removeConfigPath(cachedConfigPath);
        }

        visitedDirectories.add(directoryPath);
        final configFile = File(p.join(directoryPath, 'architecture.yaml'));
        if (configFile.existsSync()) {
          _cacheDirectories(visitedDirectories, configFile.path);
          return _load(configFile, directoryPath);
        }

        final parent = directory.parent;
        if (parent.path == directoryPath) {
          _cacheDirectories(visitedDirectories, null);
          return null;
        }
        directory = parent;
      }
    } on FileSystemException {
      return null;
    }
  }

  void _cacheDirectories(List<String> directories, String? configPath) {
    for (final directory in directories) {
      _configPathByDirectory[directory] = configPath;
    }
  }

  void _removeConfigPath(String configPath) {
    _configPathByDirectory.removeWhere(
      (_, cachedConfigPath) => cachedConfigPath == configPath,
    );
    _policyByConfigPath.remove(configPath);
  }

  ArchitecturePolicy? _load(File configFile, String repositoryRoot) {
    try {
      final modifiedAt = configFile.lastModifiedSync();
      final cached = _policyByConfigPath[configFile.path];
      if (cached != null && cached.modifiedAt == modifiedAt) {
        return cached.policy;
      }

      final result = ArchitectureConfigParser().parse(
        configFile.readAsStringSync(),
        sourceName: configFile.path,
      );
      final config = result.config;
      final policy = config == null
          ? null
          : ArchitecturePolicy(repositoryRoot: repositoryRoot, config: config);
      _policyByConfigPath[configFile.path] = (
        modifiedAt: modifiedAt,
        policy: policy,
      );
      return policy;
    } on FileSystemException {
      return null;
    }
  }
}

Map<String, String> _buildModuleRoots(
  String repositoryRoot,
  ArchitectureConfig config,
) => {
  for (final module in config.modules.values)
    module.name: p.normalize(
      p.absolute(p.join(repositoryRoot, module.path)),
    ),
};

Map<String, Set<String>> _buildAllowedDependencies(
  ArchitectureConfig config,
) => {
  for (final module in config.modules.values)
    module.name: Set.unmodifiable(
      {
        for (final groupName in module.allowedGroups)
          ...config.groups[groupName]?.modules ?? const <String>[],
      }..remove(module.name),
    ),
};
