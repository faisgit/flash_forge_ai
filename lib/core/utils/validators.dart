import '../constants/app_constants.dart';

class Validators {
  static final RegExp _emailRegx = RegExp(
     r'^[\w\.\-]+@([\w\-]+\.)+[\w\-]{2,4}$',
  );

  static String? emailValidator(String? value){
    if(value == null || value.isEmpty){
      return "Email is required";
    }

    if(!_emailRegx.hasMatch(value.trim())){
      return "Enter a valid email address";
    }

    return null;
  }

  static String? passwordValidator(String? value){
    if(value == null || value.isEmpty){
      return "Password is required";
    }

    if(value.length < AppConstants.minPasswordLength){
      return  'Passwords must be at leasr ${AppConstants.minPasswordLength} character';
    }
    return null;
  }


  static String? confirmPasswordValidators(String? value, String? orignalPassword){
    if(value == null  || value.isEmpty){
      return "Please confirm your password";
    }

    if(value != orignalPassword){
      return "Passwords do not match";
    }
    return null;
  }


   /// Generic required-field check for things like deck names.
  static String? required(String? value, {String fieldName = 'This field'}) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required.';
    }
    return null;
  }



}