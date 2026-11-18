// Automatic FlutterFlow imports
import '/backend/schema/structs/index.dart';
import '/backend/schema/enums/enums.dart';
import '/backend/supabase/supabase.dart';
import '/actions/actions.dart' as action_blocks;
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import 'index.dart'; // Imports other custom widgets
import '/custom_code/actions/index.dart'; // Imports custom actions
import '/flutter_flow/custom_functions.dart'; // Imports custom functions
import 'package:flutter/material.dart' hide RepeatMode;
// Begin custom widget code
// DO NOT REMOVE OR MODIFY THE CODE ABOVE!

// External package
import 'package:intl_mobile_field/intl_mobile_field.dart';
import 'package:intl_mobile_field/country_picker_dialog.dart';

class PhoneNumberField extends StatefulWidget {
  const PhoneNumberField({
    super.key,
    this.width,
    this.height,
    this.errorText,
    this.lebelText, // kept as-is to match your boilerplate
    this.initialCounrtyCode,
    this.getPhonenumber,
    this.borderRadius,
    this.borderColor,
    this.borderWidth,
    this.focusBorderColor,
    this.errorColor,
    this.textFieldColor,
    this.dialogueBackgroundColor,
  });

  final double? width;
  final double? height;
  final String? errorText;
  final String? lebelText;
  final int? initialCounrtyCode; // numeric dialing code (e.g., 255 for TZ)
  final Future Function(String? phonenumber)? getPhonenumber;
  final int? borderRadius;
  final Color? borderColor;
  final int? borderWidth;
  final Color? focusBorderColor;
  final Color? errorColor;
  final Color? textFieldColor;
  final Color? dialogueBackgroundColor;

  @override
  State<PhoneNumberField> createState() => _PhoneNumberFieldState();
}

class _PhoneNumberFieldState extends State<PhoneNumberField> {
  final TextEditingController _controller = TextEditingController();
  final FocusNode _focusNode = FocusNode();

  bool _hasInteracted = false;
  String? _completePhoneNumber;

  @override
  void initState() {
    super.initState();
    _focusNode.addListener(_handleFocusChange);
  }

  @override
  void dispose() {
    _controller.dispose();
    _focusNode.removeListener(_handleFocusChange);
    _focusNode.dispose();
    super.dispose();
  }

  void _handleFocusChange() {
    if (_focusNode.hasFocus) {
      setState(() {
        _hasInteracted = true;
      });
    }
  }

  // Convert numeric country code to ISO (defaults to Tanzania "TZ")
  String _getCountryCodeFromInt(int? code) {
    final countryMap = {
      1: 'US',
      44: 'GB',
      91: 'IN',
      86: 'CN',
      81: 'JP',
      49: 'DE',
      33: 'FR',
      39: 'IT',
      34: 'ES',
      880: 'BD',
      60: 'MY',
      971: 'AE',
      31: 'NL',
      255: 'TZ', // â Tanzania
    };
    return countryMap[code] ?? 'TZ'; // default TZ
  }

  @override
  Widget build(BuildContext context) {
    final countryCode = _getCountryCodeFromInt(widget.initialCounrtyCode);

    // Theme fallbacks
    final theme = Theme.of(context);
    final borderColor =
        widget.borderColor ?? theme.colorScheme.onSurface.withOpacity(0.3);
    final focusBorderColor =
        widget.focusBorderColor ?? theme.colorScheme.primary;
    final errorColor = widget.errorColor ?? theme.colorScheme.error;
    final textFieldColor = widget.textFieldColor ?? theme.colorScheme.surface;
    final dialogueBackgroundColor =
        widget.dialogueBackgroundColor ?? theme.colorScheme.surface;

    final borderRadius =
        BorderRadius.circular(widget.borderRadius?.toDouble() ?? 8.0);
    final borderWidth = widget.borderWidth?.toDouble() ?? 1.0;

    return SizedBox(
      width: widget.width,
      height: widget.height,
      child: IntlMobileField(
        controller: _controller,
        focusNode: _focusNode,
        initialCountryCode: countryCode, // â defaults to TZ
        languageCode: "en",
        decoration: InputDecoration(
          labelText: widget.lebelText ?? 'Phone Number',
          filled: true,
          fillColor: textFieldColor,
          border: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: borderColor, width: borderWidth),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: borderColor, width: borderWidth),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide:
                BorderSide(color: focusBorderColor, width: borderWidth + 0.5),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: errorColor, width: borderWidth),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: borderRadius,
            borderSide: BorderSide(color: errorColor, width: borderWidth + 0.5),
          ),
          errorStyle: TextStyle(color: errorColor),
        ),
        invalidNumberMessage:
            widget.errorText ?? 'Please enter a valid phone number',
        disableLengthCounter: true,
        pickerDialogStyle:
            PickerDialogStyle(backgroundColor: dialogueBackgroundColor),
        onChanged: (mobile) {
          if (!_hasInteracted) {
            setState(() => _hasInteracted = true);
          }
          _completePhoneNumber = mobile.completeNumber;
          if (widget.getPhonenumber != null) {
            widget.getPhonenumber!(_completePhoneNumber);
          }
        },
        onCountryChanged: (country) {
          debugPrint(
              'Country changed to: ${country.name} (${country.dialCode})');
        },
        validator: (mobileNumber) {
          if (!_hasInteracted) {
            setState(() => _hasInteracted = true);
          }
          if (mobileNumber == null || mobileNumber.number.isEmpty) {
            return widget.errorText ?? 'Please enter a phone number';
          }
          if (!RegExp(r'^[0-9]+$').hasMatch(mobileNumber.number)) {
            return widget.errorText ?? 'Only digits are allowed';
          }
          return null; // â clears error once valid
        },
      ),
    );
  }
}