import 'package:design_system/design_system.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/actions/action_stage.dart';
import 'package:design_system_widgetbook/src/base/common/inputs/input_knobs.dart';
import 'package:design_system_widgetbook/src/base/common/inputs/selection_field_use_cases.dart';
import 'package:design_system_widgetbook/src/base/common/inputs/slider_use_cases.dart';
import 'package:material_ui/material_ui.dart';
import 'package:widgetbook/widgetbook.dart';

/// `Base / Common / Inputs`: the input components, one use case per variant.
/// Other properties are knobs, with a label-length and a container-width
/// knob on every use case. Search is `Base / Common / Search`; the selection fields
/// come from [SelectionFieldUseCases], the sliders from [SliderUseCases].
abstract final class InputsFolder {
  static const String name = 'Inputs';

  /// Families in catalogue order.
  static const List<String> families = [
    'TextField',
    'PhoneField',
    'PasswordField',
    'NumberField',
    'TextArea',
    'OTP/Input',
    'OTP/Resend',
    'FormField',
    'FormGroup',
    'FormScope',
    'CountryList',
    ...SelectionFieldUseCases.families,
    ...SliderUseCases.families,
  ];

  /// The text field appearance × size as use-case names.
  static const Map<String, (DsTextFieldAppearance, DsTextFieldSize)>
  textFieldVariants = {
    'Filled Medium': (
      DsTextFieldAppearance.filled,
      DsTextFieldSize.medium,
    ),
    'Filled Compact': (
      DsTextFieldAppearance.filled,
      DsTextFieldSize.compact,
    ),
    'Outlined Medium': (
      DsTextFieldAppearance.outlined,
      DsTextFieldSize.medium,
    ),
    'Outlined Compact': (
      DsTextFieldAppearance.outlined,
      DsTextFieldSize.compact,
    ),
  };

  static WidgetbookFolder folder() => WidgetbookFolder(
    name: name,
    children: [
      _textField(),
      _phoneField(),
      _passwordField(),
      _numberField(),
      _textArea(),
      _otpInput(),
      _otpResend(),
      _formField(),
      _formGroup(),
      _formScope(),
      _countryList(),
      ...SelectionFieldUseCases.components(),
      ...SliderUseCases.components(),
    ],
  );

  static WidgetbookComponent _textField() => WidgetbookComponent(
    name: 'TextField',
    useCases: [
      for (final MapEntry(key: variant, value: (appearance, size))
          in textFieldVariants.entries)
        WidgetbookUseCase(
          name: variant,
          builder: (context) {
            final validation = InputKnobs.validation(context);
            return ActionStage(
              width: ActionKnobs.width(context),
              child: DsTextField(
                appearance: appearance,
                size: size,
                label: InputKnobs.label(context),
                placeholder: InputKnobs.placeholder,
                helperText: InputKnobs.helper,
                errorText: InputKnobs.errorOf(validation),
                successText: InputKnobs.successOf(validation),
                availability: InputKnobs.availability(context),
                required: InputKnobs.required(context),
                leadingIcon: ActionKnobs.optionalIcon(context, 'Leading icon'),
                trailingIcon: ActionKnobs.optionalIcon(
                  context,
                  'Trailing icon',
                ),
                showClearButton: InputKnobs.flag(context, 'Show clear button'),
                showCounter: InputKnobs.flag(context, 'Show counter'),
                validating: InputKnobs.flag(context, 'Validating'),
                maxLength: 100,
              ),
            );
          },
        ),
    ],
  );

  static WidgetbookComponent _phoneField() => WidgetbookComponent(
    name: 'PhoneField',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final validation = InputKnobs.validation(context);
          return ActionStage(
            width: ActionKnobs.width(context),
            child: DsPhoneField(
              label: InputKnobs.label(context, InputKnobs.phoneLabel),
              country: context.knobs.object.dropdown(
                // Widgetbook knob name. hardcoded-ui-text: allow
                label: 'Country',
                options: DsCountry.values,
                labelBuilder: (value) => value.isoCode,
              ),
              placeholder: InputKnobs.phonePlaceholder,
              helperText: InputKnobs.helper,
              errorText: InputKnobs.errorOf(validation),
              successText: InputKnobs.successOf(validation),
              availability: InputKnobs.availability(context),
              required: InputKnobs.required(context),
              onCountryPressed: () {},
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _passwordField() => WidgetbookComponent(
    name: 'PasswordField',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final validation = InputKnobs.validation(context);
          return ActionStage(
            width: ActionKnobs.width(context),
            child: DsPasswordField(
              label: InputKnobs.label(context, InputKnobs.passwordLabel),
              helperText: InputKnobs.passwordHelper,
              errorText: InputKnobs.errorOf(validation),
              successText: InputKnobs.successOf(validation),
              availability: InputKnobs.availability(context),
              required: InputKnobs.required(context),
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _numberField() => WidgetbookComponent(
    name: 'NumberField',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: DsNumberField(
            label: InputKnobs.label(context, InputKnobs.numberLabel),
            value: context.knobs.int.slider(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Value',
              initialValue: 4,
              min: 2,
              max: 50,
            ),
            min: 2,
            max: 50,
            helperText: InputKnobs.numberHelper,
            errorText: InputKnobs.validation(context) == InputValidation.error
                ? InputKnobs.error
                : null,
            availability: InputKnobs.availability(context),
            required: InputKnobs.required(context),
            onChanged: (_) {},
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _textArea() => WidgetbookComponent(
    name: 'TextArea',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: DsTextArea(
            label: InputKnobs.label(context, InputKnobs.areaLabel),
            placeholder: InputKnobs.areaPlaceholder,
            helperText: InputKnobs.helper,
            errorText: InputKnobs.validation(context) == InputValidation.error
                ? InputKnobs.error
                : null,
            maxLength: 1000,
            availability: InputKnobs.availability(context),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _otpInput() => WidgetbookComponent(
    name: 'OTP/Input',
    useCases: [
      for (final length in [4, 6])
        WidgetbookUseCase(
          name: 'Length $length',
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsOtpInput(
              length: length,
              label: InputKnobs.label(context, InputKnobs.otpLabel),
              helperText: InputKnobs.otpHelper,
              errorText: InputKnobs.validation(context) == InputValidation.error
                  ? InputKnobs.error
                  : null,
              loading: ActionKnobs.loading(context),
              availability: InputKnobs.availability(context),
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _otpResend() => WidgetbookComponent(
    name: 'OTP/Resend',
    useCases: [
      for (final status in DsOtpResendStatus.values)
        WidgetbookUseCase(
          name: _title(status.name),
          builder: (context) => ActionStage(
            width: ActionKnobs.width(context),
            child: DsOtpResend(
              status: status,
              label: InputKnobs.label(context, InputKnobs.resendLabel),
              cooldownLabel: InputKnobs.resendCooldown,
              errorText: InputKnobs.resendError,
              onPressed: () {},
            ),
          ),
        ),
    ],
  );

  static WidgetbookComponent _formField() => WidgetbookComponent(
    name: 'FormField',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) {
          final validation = InputKnobs.validation(context);
          final availability = InputKnobs.availability(context);
          return ActionStage(
            width: ActionKnobs.width(context),
            child: DsFormField(
              label: InputKnobs.label(context),
              supportingText: InputKnobs.helper,
              errorText: InputKnobs.errorOf(validation),
              successText: InputKnobs.successOf(validation),
              required: InputKnobs.required(context),
              availability: availability,
              control: DsTextField(
                label: InputKnobs.shortLabel,
                size: DsTextFieldSize.compact,
                placeholder: InputKnobs.placeholder,
                showSupporting: false,
                availability: availability,
              ),
            ),
          );
        },
      ),
    ],
  );

  static WidgetbookComponent _formGroup() => WidgetbookComponent(
    name: 'FormGroup',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: DsFormGroup(
            title: InputKnobs.label(context, InputKnobs.groupTitle),
            description: InputKnobs.groupDescription,
            errorText: InputKnobs.validation(context) == InputValidation.error
                ? InputKnobs.groupError
                : null,
            enabled: ActionKnobs.enabled(context),
            children: const [
              DsTextField(
                label: InputKnobs.shortLabel,
                placeholder: InputKnobs.placeholder,
              ),
              DsPhoneField(
                label: InputKnobs.phoneLabel,
                placeholder: InputKnobs.phonePlaceholder,
              ),
            ],
          ),
        ),
      ),
    ],
  );

  /// A name, a phone and a password in one scope: Next moves down the
  /// fields, Done on the password submits (here it only hides the keyboard).
  static WidgetbookComponent _formScope() => WidgetbookComponent(
    name: 'FormScope',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: DsFormScope(
            onSubmit: () {},
            child: const DsFormGroup(
              title: InputKnobs.groupTitle,
              description: InputKnobs.groupDescription,
              children: [
                DsTextField(
                  label: InputKnobs.shortLabel,
                  placeholder: InputKnobs.placeholder,
                  autofillHints: [AutofillHints.name],
                ),
                DsPhoneField(
                  label: InputKnobs.phoneLabel,
                  placeholder: InputKnobs.phonePlaceholder,
                ),
                DsPasswordField(
                  label: InputKnobs.passwordLabel,
                  helperText: InputKnobs.passwordHelper,
                ),
              ],
            ),
          ),
        ),
      ),
    ],
  );

  static WidgetbookComponent _countryList() => WidgetbookComponent(
    name: 'CountryList',
    useCases: [
      WidgetbookUseCase(
        name: 'Default',
        builder: (context) => ActionStage(
          width: ActionKnobs.width(context),
          child: DsCountryList(
            selected: context.knobs.object.dropdown<DsCountry>(
              // Widgetbook knob name. hardcoded-ui-text: allow
              label: 'Selected',
              options: DsCountry.values,
              labelBuilder: (value) => value.isoCode,
            ),
            onSelected: (_) {},
          ),
        ),
      ),
    ],
  );

  static String _title(String name) =>
      '${name[0].toUpperCase()}${name.substring(1)}';
}
