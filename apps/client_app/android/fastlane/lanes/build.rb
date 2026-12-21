platform :android do
  desc "Build a signed AAB for the given flavor and services. Returns the AAB path."
  private_lane :build do |options|
    flavor = options[:flavor] || UI.user_error!("build requires flavor:<development|production>")
    services = options[:services] || UI.user_error!("build requires services:<gms|no-gms>")
    flavor_config(flavor)
    variant = android_variant(flavor, services)

    dart_args = flutter_dart_define_args(flavor) + ["--dart-define=SERVICES=#{services}"]

    clean_previous_aab(variant)

    Dir.chdir(PROJECT_ROOT) do
      cmd = [
        "flutter", "build", "appbundle",
        "--flavor", variant,
        "--release",
        *dart_args,
      ]
      if ci? && (bn = ci_build_number_from_github_run_id)
        cmd += ["--build-number", bn]
        UI.message("Android build number: #{bn} (last 5 decimal digits of GITHUB_RUN_ID, 0 → 1)")
      end
      sh(*cmd)
    end

    aab = find_built_aab(variant)
    UI.user_error!("AAB not found in #{aab_dir(variant)}") if aab.nil?
    aab
  end
end
