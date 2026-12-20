import 'package:material_ui/material_ui.dart';

import '../../app/ui/ui.dart';

class AuthLayout extends StatelessWidget {
  const AuthLayout({required this.title, required this.child, super.key});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(SpendlySpacing.xl),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Center(child: SpendlyLogo(size: 64)),
                  const SizedBox(height: SpendlySpacing.sm),
                  ExcludeSemantics(
                    child: Text(
                      'Spendly',
                      textAlign: TextAlign.center,
                      style: textTheme.headlineMedium?.copyWith(
                        color: context.palette.primary,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(height: SpendlySpacing.xl),
                  Semantics(
                    header: true,
                    child: Text(title, style: textTheme.titleLarge),
                  ),
                  const SizedBox(height: SpendlySpacing.lg),
                  child,
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class PasswordField extends StatefulWidget {
  const PasswordField({
    required this.controller,
    required this.validator,
    required this.autofillHints,
    this.label = 'Senha',
    this.hint,
    this.errorText,
    this.enabled = true,
    this.onSubmitted,
    super.key,
  });

  final TextEditingController controller;
  final FormFieldValidator<String> validator;
  final Iterable<String> autofillHints;
  final String label;
  final String? hint;
  final String? errorText;
  final bool enabled;
  final VoidCallback? onSubmitted;

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  var _obscured = true;

  @override
  Widget build(BuildContext context) {
    return SpendlyTextField(
      label: widget.label,
      hint: widget.hint,
      controller: widget.controller,
      validator: widget.validator,
      errorText: widget.errorText,
      enabled: widget.enabled,
      obscureText: _obscured,
      keyboardType: TextInputType.visiblePassword,
      textInputAction: TextInputAction.done,
      autofillHints: widget.autofillHints,
      onFieldSubmitted: (_) => widget.onSubmitted?.call(),
      suffixIcon: IconButton(
        tooltip: _obscured ? 'Mostrar senha' : 'Ocultar senha',
        icon: Icon(_obscured ? Icons.visibility : Icons.visibility_off),
        onPressed: () => setState(() => _obscured = !_obscured),
      ),
    );
  }
}
