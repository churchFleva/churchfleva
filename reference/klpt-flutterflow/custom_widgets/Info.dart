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

class Info extends StatefulWidget {
  const Info({
    super.key,
    this.width,
    this.height,
    this.gender,
    this.ageGroup,
    this.maritalStatus,
    this.department,
    this.onComplete,
  });

  final double? width;
  final double? height;
  final List<GenderStruct>? gender;
  final List<AgeGroupsStruct>? ageGroup;
  final List<MaritalStatusStruct>? maritalStatus;
  final List<DepartmentsStruct>? department;
  final Function(
    String firstName,
    String? middleName,
    String lastName,
    int? genderId,
    int? maritalStatusId,
    String? phoneNumber,
    String? email,
    int? ageGroupId,
    int? departmentId,
  )? onComplete;

  @override
  State<Info> createState() => _InfoState();
}

class _InfoState extends State<Info> {
  final _formKey = GlobalKey<FormState>();
  int _currentStep = 0;

  // Form controllers
  final TextEditingController _firstNameController = TextEditingController();
  final TextEditingController _middleNameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _phoneController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();

  // Selected values
  int? _selectedGenderId;
  int? _selectedMaritalStatusId;
  int? _selectedAgeGroupId;
  int? _selectedDepartmentId;

  // Validation flags
  bool _firstNameValidated = false;
  bool _lastNameValidated = false;
  bool _genderValidated = false;
  bool _ageGroupValidated = false;

  @override
  void initState() {
    super.initState();

    // Add listeners to mandatory fields
    _firstNameController.addListener(_validateFirstName);
    _lastNameController.addListener(_validateLastName);
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    _phoneController.dispose();
    _emailController.dispose();
    super.dispose();
  }

  void _validateFirstName() {
    setState(() {
      _firstNameValidated = _firstNameController.text.trim().isNotEmpty;
    });
  }

  void _validateLastName() {
    setState(() {
      _lastNameValidated = _lastNameController.text.trim().isNotEmpty;
    });
  }

  void _validateGender() {
    setState(() {
      _genderValidated = _selectedGenderId != null;
    });
  }

  void _validateAgeGroup() {
    setState(() {
      _ageGroupValidated = _selectedAgeGroupId != null;
    });
  }

  bool get _step1Valid =>
      _firstNameValidated && _lastNameValidated && _genderValidated;
  bool get _step2Valid => _ageGroupValidated;

  void _nextStep() {
    if (_currentStep == 0 && _step1Valid) {
      setState(() => _currentStep = 1);
    } else if (_currentStep == 1 && _step2Valid) {
      _submitForm();
    }
  }

  void _previousStep() {
    if (_currentStep > 0) {
      setState(() => _currentStep--);
    }
  }

  void _submitForm() {
    if (_formKey.currentState?.validate() ?? false) {
      widget.onComplete?.call(
        _firstNameController.text.trim(),
        _middleNameController.text.trim().isNotEmpty
            ? _middleNameController.text.trim()
            : null,
        _lastNameController.text.trim(),
        _selectedGenderId,
        _selectedMaritalStatusId,
        _phoneController.text.trim().isNotEmpty
            ? _phoneController.text.trim()
            : null,
        _emailController.text.trim().isNotEmpty
            ? _emailController.text.trim()
            : null,
        _selectedAgeGroupId,
        _selectedDepartmentId,
      );

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Information saved successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    }
  }

  String? _validateEmail(String? value) {
    if (value == null || value.isEmpty) return null;

    final emailRegex = RegExp(
      r'^[a-zA-Z0-9._%+-]+@[a-zA-Z0-9.-]+\.[a-zA-Z]{2,}$',
    );

    if (!emailRegex.hasMatch(value)) {
      return 'Please enter a valid email address';
    }
    return null;
  }

  String? _validatePhone(String? value) {
    if (value == null || value.isEmpty) return null;

    // Basic phone validation - you can customize this
    final phoneRegex = RegExp(r'^[0-9+\-\s]{10,15}$');
    if (!phoneRegex.hasMatch(value)) {
      return 'Please enter a valid phone number';
    }
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Container(
      width: widget.width,
      height: widget.height,
      padding: const EdgeInsets.all(20.0),
      child: Form(
        key: _formKey,
        child: Stepper(
          currentStep: _currentStep,
          onStepContinue: _nextStep,
          onStepCancel: _previousStep,
          onStepTapped: (step) {
            // Only allow going to step 2 if step 1 is valid
            if (step == 1 && !_step1Valid) return;
            setState(() => _currentStep = step);
          },
          controlsBuilder: (context, details) {
            return Padding(
              padding: const EdgeInsets.only(top: 20.0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  if (_currentStep > 0)
                    ElevatedButton(
                      onPressed: details.onStepCancel,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.grey[300],
                        foregroundColor: Colors.black,
                      ),
                      child: const Text('Back'),
                    )
                  else
                    const SizedBox(width: 100),
                  ElevatedButton(
                    onPressed: _currentStep == 0
                        ? (_step1Valid ? details.onStepContinue : null)
                        : (_step2Valid ? details.onStepContinue : null),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: _currentStep == 0
                          ? (_step1Valid ? Colors.blue : Colors.grey)
                          : (_step2Valid ? Colors.green : Colors.grey),
                      foregroundColor: Colors.white,
                    ),
                    child: Text(_currentStep == 0 ? 'Next' : 'Done'),
                  ),
                ],
              ),
            );
          },
          steps: [
            // Step 1: Personal Information
            Step(
              title: const Text('Personal Information'),
              subtitle: const Text('Required fields: Name and Gender'),
              isActive: _currentStep >= 0,
              state: _currentStep > 0 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // First Name (Required)
                  TextFormField(
                    controller: _firstNameController,
                    decoration: InputDecoration(
                      labelText: 'First Name *',
                      hintText: 'Enter your first name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      errorText: !_firstNameValidated &&
                              _firstNameController.text.isNotEmpty
                          ? 'First name is required'
                          : null,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'First name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Middle Name (Optional)
                  TextFormField(
                    controller: _middleNameController,
                    decoration: InputDecoration(
                      labelText: 'Middle Name',
                      hintText: 'Enter your middle name (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Last Name (Required)
                  TextFormField(
                    controller: _lastNameController,
                    decoration: InputDecoration(
                      labelText: 'Last Name *',
                      hintText: 'Enter your last name',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      errorText: !_lastNameValidated &&
                              _lastNameController.text.isNotEmpty
                          ? 'Last name is required'
                          : null,
                    ),
                    validator: (value) {
                      if (value == null || value.isEmpty) {
                        return 'Last name is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Gender Dropdown (Required)
                  DropdownButtonFormField<int>(
                    value: _selectedGenderId,
                    decoration: InputDecoration(
                      labelText: 'Gender *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      errorText: !_genderValidated && _selectedGenderId == null
                          ? 'Gender is required'
                          : null,
                    ),
                    hint: const Text('Select your gender'),
                    items: widget.gender
                            ?.map((gender) => DropdownMenuItem<int>(
                                  value: gender.id,
                                  child: Text(gender.name),
                                ))
                            .toList() ??
                        [],
                    onChanged: (value) {
                      setState(() {
                        _selectedGenderId = value;
                        _validateGender();
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Gender is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 16),

                  // Marital Status Dropdown (Optional)
                  DropdownButtonFormField<int>(
                    value: _selectedMaritalStatusId,
                    decoration: InputDecoration(
                      labelText: 'Marital Status',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    hint: const Text('Select marital status (optional)'),
                    items: widget.maritalStatus
                            ?.map((status) => DropdownMenuItem<int>(
                                  value: status.id,
                                  child: Text(status.statusName),
                                ))
                            .toList() ??
                        [],
                    onChanged: (value) {
                      setState(() {
                        _selectedMaritalStatusId = value;
                      });
                    },
                  ),
                  const SizedBox(height: 16),

                  // Phone Number (Optional)
                  TextFormField(
                    controller: _phoneController,
                    decoration: InputDecoration(
                      labelText: 'Phone Number',
                      hintText: 'Enter your phone number (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    keyboardType: TextInputType.phone,
                    validator: _validatePhone,
                  ),
                  const SizedBox(height: 16),

                  // Email (Optional)
                  TextFormField(
                    controller: _emailController,
                    decoration: InputDecoration(
                      labelText: 'Email',
                      hintText: 'Enter your email (optional)',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    keyboardType: TextInputType.emailAddress,
                    validator: _validateEmail,
                  ),
                ],
              ),
            ),

            // Step 2: Additional Information
            Step(
              title: const Text('Additional Information'),
              subtitle: const Text('Required: Age Group'),
              isActive: _currentStep >= 1,
              state: _currentStep > 1 ? StepState.complete : StepState.indexed,
              content: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Age Group Dropdown (Required)
                  DropdownButtonFormField<int>(
                    value: _selectedAgeGroupId,
                    decoration: InputDecoration(
                      labelText: 'Age Group *',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                      errorText:
                          !_ageGroupValidated && _selectedAgeGroupId == null
                              ? 'Age group is required'
                              : null,
                    ),
                    hint: const Text('Select your age group'),
                    items: widget.ageGroup
                            ?.map((ageGroup) => DropdownMenuItem<int>(
                                  value: ageGroup.id,
                                  child: Text(
                                      '${ageGroup.groupName} (${ageGroup.ageRange})'),
                                ))
                            .toList() ??
                        [],
                    onChanged: (value) {
                      setState(() {
                        _selectedAgeGroupId = value;
                        _validateAgeGroup();
                      });
                    },
                    validator: (value) {
                      if (value == null) {
                        return 'Age group is required';
                      }
                      return null;
                    },
                  ),
                  const SizedBox(height: 24),

                  // Department Dropdown (Optional)
                  DropdownButtonFormField<int>(
                    value: _selectedDepartmentId,
                    decoration: InputDecoration(
                      labelText: 'Department',
                      border: OutlineInputBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    hint: const Text('Select department (optional)'),
                    items: widget.department
                            ?.map((dept) => DropdownMenuItem<int>(
                                  value: dept.id,
                                  child: Text(dept.name),
                                ))
                            .toList() ??
                        [],
                    onChanged: (value) {
                      setState(() {
                        _selectedDepartmentId = value;
                      });
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}