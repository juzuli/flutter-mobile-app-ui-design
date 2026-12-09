---
block: auth-form
archetype: sign-in / sign-up / any short credential form
use-when: email + password sign-in, account creation, password reset
tells-avoided: [7, 18, 24, 35, 41, 42, 43, 44, 53]
dials: EXPRESSION 1-7, DENSITY 3-5
---

# Sign-in form

## Structure
- `AppBar` with the implied back button if this screen is pushed; no custom back arrow.
- Short title (`headlineSmall`) only if there is no AppBar title; one supporting line at
  most. No mascot, no "Welcome back!".
- Fields in an `AutofillGroup`, each with `labelText`, the right `keyboardType`,
  `autofillHints`, `textInputAction` (`next` then `done`), and validation shown under
  the field. Password has a show/hide `IconButton` with a `tooltip`.
- Submit: full-width `FilledButton`, shows a small progress indicator *inside* itself
  while working, disabled meanwhile. Visible with the keyboard open.
- Server errors inline above the button (or under the relevant field), not a dialog.
- Secondary actions (`TextButton`): forgot password, create account. Social sign-in
  buttons, if any, follow the providers' brand rules and come after the form.
- `TextInput.finishAutofillContext()` after a successful sign-in so password managers
  offer to save.

## Code

```dart
// file: lib/blocks/sign_in_form.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/tokens.dart';

class SignInForm extends StatefulWidget {
  const SignInForm({super.key, required this.onSignIn, required this.onForgotPassword});

  /// Returns an error message, or null on success.
  final Future<String?> Function(String email, String password) onSignIn;
  final VoidCallback onForgotPassword;

  @override
  State<SignInForm> createState() => _SignInFormState();
}

class _SignInFormState extends State<SignInForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _obscure = true;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    final error = await widget.onSignIn(_email.text.trim(), _password.text);
    if (!mounted) return;
    if (error == null) TextInput.finishAutofillContext();
    setState(() {
      _busy = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: const Text('Sign in')),
      body: SafeArea(
        top: false,
        child: Form(
          key: _formKey,
          child: AutofillGroup(
            child: ListView(
              padding: const EdgeInsets.all(AppSpace.screen),
              children: [
                TextFormField(
                  controller: _email,
                  decoration: const InputDecoration(labelText: 'Email'),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  autocorrect: false,
                  textInputAction: TextInputAction.next,
                  validator: (v) => (v == null || !v.contains('@')) ? 'Enter your email address' : null,
                ),
                const SizedBox(height: AppSpace.lg),
                TextFormField(
                  controller: _password,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(_obscure ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  obscureText: _obscure,
                  autofillHints: const [AutofillHints.password],
                  textInputAction: TextInputAction.done,
                  onFieldSubmitted: (_) => _submit(),
                  validator: (v) => (v == null || v.isEmpty) ? 'Enter your password' : null,
                ),
                if (_error != null) ...[
                  const SizedBox(height: AppSpace.lg),
                  Text(_error!, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error)),
                ],
                const SizedBox(height: AppSpace.xl),
                FilledButton(
                  style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(52)),
                  onPressed: _busy ? null : _submit,
                  child: _busy
                      ? const SizedBox.square(dimension: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : const Text('Sign in'),
                ),
                const SizedBox(height: AppSpace.sm),
                TextButton(onPressed: widget.onForgotPassword, child: const Text('Forgot password?')),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
```

Short forms like this keep the button inline at the end of the scroll view (it scrolls
into view above the keyboard). Longer forms use the sticky-footer layout from
`skeletons.md` (Keyboard-safe form).

## Checks
- Field metrics from the scan: labels == fields, every field has `keyboardType` or is
  plain text, autofill hints on credentials, `textInputAction` on every field.
- Keyboard shot: submit visible or reachable by scrolling; nothing important hidden.
- No dialogs for errors or success.
