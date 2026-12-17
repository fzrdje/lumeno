import 'package:material_ui/material_ui.dart';

import 'package:lumeno/services/auth_service.dart';
import 'package:lumeno/widgets/auth_widgets.dart';

class ForgotPasswordScreen extends StatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  State<ForgotPasswordScreen> createState() => _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends State<ForgotPasswordScreen> with BusyMixin {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();

  @override
  void dispose() {
    _email.dispose();
    super.dispose();
  }

  Future<void> _send() async {
    if (!_form.currentState!.validate()) return;
    final ok = await runBusy(() => AuthService.resetPassword(_email.text));
    if (ok && mounted) {
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content:
              Text('If an account exists for that email, a reset link is on its way.')));
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    return AuthScaffold(
      subtitle: "We'll email you a link to reset your password",
      showBack: true,
      child: Form(
        key: _form,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextFormField(
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(
                  labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
              validator: validateEmail,
              onFieldSubmitted: (_) => _send(),
            ),
            const SizedBox(height: 16),
            BusyButton(label: 'Send reset link', busy: busy, onPressed: _send),
          ],
        ),
      ),
    );
  }
}