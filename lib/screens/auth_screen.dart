import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({super.key, required this.auth});

  final AuthService auth;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _emailController = TextEditingController();
  final _emailFocus = FocusNode();
  Timer? _resendTimer;
  bool _emailSent = false;
  bool _busy = false;
  bool _completing = false;
  int _resendSeconds = 0;
  String? _error;

  String get _email => AuthService.normalizeEmail(_emailController.text);

  @override
  void initState() {
    super.initState();
    widget.auth.addListener(_handleAccountChanged);
  }

  @override
  void didUpdateWidget(covariant AuthScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.auth == widget.auth) return;
    oldWidget.auth.removeListener(_handleAccountChanged);
    widget.auth.addListener(_handleAccountChanged);
  }

  @override
  void dispose() {
    widget.auth.removeListener(_handleAccountChanged);
    _resendTimer?.cancel();
    _emailController.dispose();
    _emailFocus.dispose();
    super.dispose();
  }

  void _handleAccountChanged() {
    if (!_emailSent || _completing || !widget.auth.isSignedIn) return;
    _completing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) Navigator.of(context).pop(true);
    });
  }

  Future<void> _sendLink() async {
    if (_busy) return;
    if (!AuthService.isValidEmail(_email)) {
      setState(() => _error = 'Digite um e-mail válido para continuar.');
      _emailFocus.requestFocus();
      return;
    }

    FocusScope.of(context).unfocus();
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await widget.auth.sendLink(_email);
      if (!mounted) return;
      setState(() {
        _busy = false;
        _emailSent = true;
      });
      _startResendCooldown();
      _handleAccountChanged();
    } on AuthFailure catch (error) {
      if (!mounted) return;
      setState(() {
        _busy = false;
        _error = error.message;
      });
    }
  }

  void _startResendCooldown() {
    _resendTimer?.cancel();
    setState(() => _resendSeconds = 60);
    _resendTimer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (!mounted) return;
      setState(() {
        _resendSeconds -= 1;
        if (_resendSeconds <= 0) timer.cancel();
      });
    });
  }

  void _changeEmail() {
    if (_busy) return;
    _resendTimer?.cancel();
    setState(() {
      _emailSent = false;
      _resendSeconds = 0;
      _error = null;
    });
    _emailFocus.requestFocus();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
    backgroundColor: Colors.transparent,
    resizeToAvoidBottomInset: true,
    body: AppBackground(
      child: SafeArea(
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 540),
            child: Column(
              children: [
                Align(
                  alignment: Alignment.centerLeft,
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(12, 8, 20, 0),
                    child: AppIconButton(
                      icon: Icons.close_rounded,
                      tooltip: 'Fechar acesso',
                      onPressed: _busy ? null : () => Navigator.of(context).pop(),
                    ),
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    key: const PageStorageKey('auth-scroll'),
                    keyboardDismissBehavior:
                        ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 24, 24, 32),
                    child: AnimatedSwitcher(
                      duration: context.motion(const Duration(milliseconds: 220)),
                      switchInCurve: Curves.easeOutCubic,
                      switchOutCurve: Curves.easeInCubic,
                      child: KeyedSubtree(
                        key: ValueKey(_emailSent),
                        child: _emailSent
                            ? _buildConfirmationStep()
                            : _buildEmailStep(),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    ),
  );

  Widget _buildEmailStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Align(
        child: AppIconBadge(
          icon: Icons.mark_email_read_outlined,
          size: 66,
          color: AppTheme.primary,
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Entre no QMath',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 10),
      Text(
        'Crie sua conta ou acesse uma existente usando somente seu e-mail. Sem senha ou código.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: context.textSecondary,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 32),
      TextField(
        key: const Key('auth-email-field'),
        controller: _emailController,
        focusNode: _emailFocus,
        enabled: !_busy,
        autofocus: true,
        keyboardType: TextInputType.emailAddress,
        textInputAction: TextInputAction.send,
        autofillHints: const [AutofillHints.email],
        autocorrect: false,
        enableSuggestions: false,
        onSubmitted: (_) => _sendLink(),
        style: TextStyle(color: context.textPrimary, fontSize: 16),
        decoration: _inputDecoration(
          label: 'E-mail',
          hint: 'voce@exemplo.com',
          icon: Icons.alternate_email_rounded,
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        _ErrorNotice(message: _error!),
      ],
      const SizedBox(height: 22),
      AppButton(
        label: _busy ? 'Enviando link…' : 'Enviar link de acesso',
        icon: _busy ? null : Icons.arrow_forward_rounded,
        onPressed: _busy ? null : _sendLink,
      ),
      const SizedBox(height: 22),
      Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.lock_outline_rounded, size: 18, color: context.textSecondary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              'Seu progresso e ranking continuam salvos somente neste aparelho.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.textSecondary,
                height: 1.5,
              ),
            ),
          ),
        ],
      ),
    ],
  );

  Widget _buildConfirmationStep() => Column(
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      const Align(
        child: AppIconBadge(
          icon: Icons.mark_email_read_outlined,
          size: 66,
          color: AppTheme.purple,
        ),
      ),
      const SizedBox(height: 24),
      Text(
        'Confirme pelo e-mail',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineMedium,
      ),
      const SizedBox(height: 10),
      Text(
        'Enviamos um link de acesso para',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
          color: context.textSecondary,
          height: 1.5,
        ),
      ),
      const SizedBox(height: 5),
      Text(
        _email,
        textAlign: TextAlign.center,
        maxLines: 2,
        overflow: TextOverflow.ellipsis,
        style: Theme.of(context).textTheme.titleSmall,
      ),
      const SizedBox(height: 28),
      Container(
        padding: const EdgeInsets.all(17),
        decoration: BoxDecoration(
          color: AppTheme.primary.withAlpha(context.isDarkTheme ? 20 : 10),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: AppTheme.primary.withAlpha(32)),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Icon(
              Icons.schedule_rounded,
              color: AppTheme.primary,
              size: 23,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Aguardando confirmação',
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Toque no link do e-mail. Esta tela fechará automaticamente quando o acesso for confirmado.',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: context.textSecondary,
                      height: 1.5,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
      if (_error != null) ...[
        const SizedBox(height: 16),
        _ErrorNotice(message: _error!),
      ],
      const SizedBox(height: 18),
      Wrap(
        alignment: WrapAlignment.center,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          TextButton(
            onPressed: _busy || _resendSeconds > 0
                ? null
                : _sendLink,
            child: Text(
              _resendSeconds > 0
                  ? 'Reenviar em ${_resendSeconds}s'
                  : 'Reenviar link',
            ),
          ),
          TextButton(
            onPressed: _busy ? null : _changeEmail,
            child: const Text('Alterar e-mail'),
          ),
        ],
      ),
      const SizedBox(height: 8),
      Text(
        'O link é de uso único e expira automaticamente. Confira também a caixa de spam.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodySmall?.copyWith(
          color: context.textSecondary,
          height: 1.5,
        ),
      ),
    ],
  );

  InputDecoration _inputDecoration({
    required String label,
    required String hint,
    IconData? icon,
  }) {
    final border = OutlineInputBorder(
      borderRadius: BorderRadius.circular(18),
      borderSide: BorderSide(color: context.hairline),
    );
    return InputDecoration(
      labelText: label,
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon, size: 21),
      filled: true,
      fillColor: context.cardSurface.withAlpha(context.isDarkTheme ? 155 : 210),
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 18),
      border: border,
      enabledBorder: border,
      disabledBorder: border,
      focusedBorder: border.copyWith(
        borderSide: const BorderSide(color: AppTheme.primary, width: 1.5),
      ),
    );
  }
}

class _ErrorNotice extends StatelessWidget {
  const _ErrorNotice({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) => Semantics(
    liveRegion: true,
    child: Container(
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: AppTheme.red.withAlpha(context.isDarkTheme ? 24 : 12),
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: AppTheme.red.withAlpha(35)),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(Icons.error_outline_rounded, color: AppTheme.red, size: 20),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.isDarkTheme ? AppTheme.redBright : AppTheme.red,
                height: 1.45,
              ),
            ),
          ),
        ],
      ),
    ),
  );
}
