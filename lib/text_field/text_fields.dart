import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../theme/theme_services.dart';

class TextFields with ChangeNotifier {
 

  inputFieldWithColor({
    required BuildContext context,
    required controller,
    required label,
    required keyboardType,
    required obscureText,
  }) {
    return Form(
      child: TextFormField(
        style: const TextStyle(color: Colors.white),
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: const TextStyle(color: Colors.grey),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: const BorderSide(
                //color: Colors.grey,
                ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'^\s')),
        ],
      ),
    );
  }

  inputField({
    required BuildContext context,
    required controller,
    required label,
    required keyboardType,
    required obscureText,
    required textCapitalization,
  }) {
    return Form(
      child: TextFormField(
        textCapitalization: textCapitalization,
        style: TextStyle(
            color:
                Provider.of<ThemeServices>(context, listen: false).textColor),
        controller: controller,
        keyboardType: keyboardType,
        obscureText: obscureText,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'^\s')),
        ],
      ),
    );
  }

  numOnlyInputField({
    required BuildContext context,
    required controller,
    required label,
  }) {
    return Form(
      child: TextFormField(
        style: TextStyle(
            color:
                Provider.of<ThemeServices>(context, listen: false).textColor),
        controller: controller,
        keyboardType: TextInputType.number,
        obscureText: false,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'^\s')),
          FilteringTextInputFormatter.digitsOnly,
        ],
      ),
    );
  }

  usernameInputFieldWithColor({
    required controller,
    required BuildContext context,
  }) {
    return Form(
      child: TextFormField(
        style: const TextStyle(color: Colors.white),
        controller: controller,
        keyboardType: TextInputType.name,
        decoration: InputDecoration(
          labelText: "Username",
          labelStyle: const TextStyle(color: Colors.grey),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: const BorderSide(
                //color: Colors.grey,
                ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'^\s')),
          FilteringTextInputFormatter.allow(RegExp("[a-za-z0-9_]")),
        ],
      ),
    );
  }

  usernameInputField({
    required controller,
    required BuildContext context,
  }) {
    return Form(
      child: TextFormField(
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        controller: controller,
        keyboardType: TextInputType.name,
        decoration: InputDecoration(
          labelText: "Username",
          labelStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'^\s')),
          FilteringTextInputFormatter.allow(RegExp("[a-za-z0-9_]")),
        ],
      ),
    );
  }

  forgotPasswordInputField({
    required controller,
    required label,
    required keyboardType,
    required BuildContext context,
  }) {
    return Form(
      child: TextFormField(
        style: TextStyle(
          color: Provider.of<ThemeServices>(context, listen: false).textColor,
        ),
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          labelText: label,
          labelStyle: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          floatingLabelBehavior: FloatingLabelBehavior.auto,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(20.0),
            borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .indicatorColor),
          ),
        ),
        inputFormatters: [
          FilteringTextInputFormatter.deny(RegExp(r'^\s')),
        ],
      ),
    );
  }

  pickDOB({required onTap, required date}) {
    return MouseRegion(
      cursor: SystemMouseCursors.click,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          padding: const EdgeInsets.all(8.0),
          decoration: BoxDecoration(
              border: Border.all(
                color: Colors.grey,
              ),
              borderRadius: BorderRadius.circular(20.0)),
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Date of birth',
                style: TextStyle(
                  fontSize: 15.0,
                  color: Colors.grey,
                ),
              ),
              const SizedBox(height: 5.0),
              Text(
                '${date.day}/${date.month}/${date.year}',
                style: const TextStyle(
                  fontSize: 16.0,
                  color: Colors.white,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  multiLineTextField(
      {required BuildContext context, required controller, required label}) {
    return Container(
      constraints: const BoxConstraints(
        maxHeight: 200.0,
      ),
      child: Form(
        child: TextFormField(
          textCapitalization: TextCapitalization.sentences,
          style: TextStyle(
            color: Provider.of<ThemeServices>(context, listen: false).textColor,
          ),
          controller: controller,
          keyboardType: TextInputType.multiline,
          maxLines: null,
          maxLength: 2000,
          decoration: InputDecoration(
            labelText: label,
            labelStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.auto,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            enabledBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            focusedBorder: OutlineInputBorder(
              borderRadius: BorderRadius.circular(20.0),
              borderSide: BorderSide(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor),
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'^\s')),
          ],
        ),
      ),
    );
  }

  searchInputField({
    required BuildContext context,
    required controller,
    required suffix,
    required onFieldSubmitted,
    required onChanged,
  }) {
    return SizedBox(
      child: Form(
        child: TextFormField(
          style: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor),
          onFieldSubmitted: onFieldSubmitted,
          onChanged: onChanged,
          controller: controller,
          keyboardType: TextInputType.name,
          decoration: InputDecoration(
            suffixIcon: suffix,
            hintText: "Search Username",
            hintStyle: TextStyle(
              color:
                  Provider.of<ThemeServices>(context, listen: false).textColor,
            ),
            floatingLabelBehavior: FloatingLabelBehavior.auto,
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                color: Provider.of<ThemeServices>(context, listen: false)
                    .textColor,
              ),
            ),
            border: UnderlineInputBorder(
              borderSide: BorderSide(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .textColor),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(
                  color: Provider.of<ThemeServices>(context, listen: false)
                      .indicatorColor),
            ),
          ),
          inputFormatters: [
            FilteringTextInputFormatter.deny(RegExp(r'^\s')),
          ],
        ),
      ),
    );
  }

}
