import 'package:flutter/widgets.dart';

import '../../../../../widgets/TCustomPasswordField.dart';
import '../../../../../widgets/TCustomTextField.dart';

class LoginForm extends StatelessWidget {
  const LoginForm({
    super.key,
    required this.emailController,
    required this.passwordController,
  });

  final TextEditingController emailController;
  final TextEditingController passwordController;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        TCustomTextField(controller: emailController),
        TCustomPasswordField(
          controller: passwordController,
          obscure: true,
          isPass: true,
        ),
      ],
    );
  }
}
