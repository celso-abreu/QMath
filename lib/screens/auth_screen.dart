import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../services/auth_service.dart';
import '../theme/app_theme.dart';
import '../widgets/app_background.dart';
import '../widgets/app_controls.dart';
import '../widgets/glass_container.dart';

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
    if (mounted) Navigator.of(context).pop(true);
  }

  Future<void> _sendLink() async {
    if (_busy) return;
    if (!AuthService.isValidEmail(_email)) {
      setState(() => _error = 'Digite um e-mail válido, como voce@exemplo.com.');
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
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 10, 12, 0),
                  child: Row(
                  children: [
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerLeft,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const AppLogo(size: 38, showWordmark: false),
                            const SizedBox(width: 10),
                            Flexible(
                              child: Text(
                              'QMath',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: Theme.of(context).textTheme.titleLarge,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    AppIconButton(
                        icon: Icons.close_rounded,
                        tooltip: 'Fechar acesso',
                        onPressed: () => Navigator.of(context).pop(),
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: LayoutBuilder(
                    builder: (context, constraints) => SingleChildScrollView(
                      key: const PageStorageKey('auth-scroll'),
                      keyboardDismissBehavior:
                          ScrollViewKeyboardDismissBehavior.onDrag,
                      padding: const EdgeInsets.fromLTRB(24, 28, 24, 32),
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          minHeight: (constraints.maxHeight - 60)
                              .clamp(0.0, double.infinity)
                              .toDouble(),
                        ),
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            AnimatedSwitcher(
                              duration: context.motion(
                                const Duration(milliseconds: 220),
                              ),
                              switchInCurve: Curves.easeOutCubic,
                              switchOutCurve: Curves.easeInCubic,
                              child: KeyedSubtree(
                                key: ValueKey(_emailSent),
                                child: _emailSent
                                    ? _buildConfirmationStep()
                                    : _buildEmailStep(),
                              ),
                            ),
                          ],
                        ),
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
        child: AppPill(
          label: 'ACESSO SEM SENHA',
          icon: Icons.verified_user_outlined,
          color: AppTheme.primary,
        ),
      ),
      const SizedBox(height: 20),
      Text(
          'Entre no QMath',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.headlineLarge,
      ),
      const SizedBox(height: 12),
      Text(
        'Crie sua conta ou acesse uma existente com um link. Sem senha e sem código.',
        textAlign: TextAlign.center,
        style: Theme.of(context).textTheme.bodyLarge?.copyWith(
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
        onChanged: (_) {
          if (_error != null) setState(() => _error = null);
        },
        onSubmitted: (_) => _sendLink(),
        style: TextStyle(color: context.textPrimary, fontSize: 16),
        decoration: _inputDecoration(
          label: 'E-mail',
          hint: 'voce@exemplo.com',
          icon: Icons.alternate_email_rounded,
        ).copyWith(
          helperText: 'Você receberá um link de uso único.',
          helperMaxLines: 2,
          errorText: _error,
          errorMaxLines: 3,
        ),
      ),
      const SizedBox(height: 22),
      Semantics(
        liveRegion: true,
        child: AppButton(
          label: _busy ? 'Enviando link…' : 'Enviar link de acesso',
          icon: _busy ? null : Icons.arrow_forward_rounded,
          isLoading: _busy,
          onPressed: _busy ? null : _sendLink,
        ),
      ),
      const SizedBox(height: 24),
      const _PrivacyNote(),
      const SizedBox(height: 8),
      Center(
        child: TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Continuar sem conta'),
        ),
      ),
    ],
  );

  Widget _buildConfirmationStep() => Semantics(
    liveRegion: true,
    label: 'Link enviado para $_email. Aguardando confirmação do acesso.',
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Align(
          child: AppPill(
            label: 'ETAPA 2 DE 2',
            icon: Icons.mark_email_read_outlined,
            color: AppTheme.purple,
          ),
        ),
        const SizedBox(height: 20),
        Text(
          'Aguardando confirmação',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.headlineLarge,
        ),
        const SizedBox(height: 12),
        Text(
          'Confirme pelo e-mail',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: context.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          'Enviamos o link para',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodyLarge?.copyWith(
            color: context.textSecondary,
          ),
        ),
        const SizedBox(height: 5),
        Text(
          _email,
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
            color: AppTheme.primaryDark,
          ),
        ),
        const SizedBox(height: 28),
        GlassContainer(
          blur: 0,
          opacity: context.isDarkTheme ? 0.48 : 0.64,
          borderRadius: 24,
          shadows: const [],
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
          child: const Column(
            children: [
              _HandoffStep(
                number: '1',
                title: 'Abra seu e-mail',
                description: 'Procure a mensagem de acesso do QMath.',
              ),
              Divider(height: 1),
              _HandoffStep(
                number: '2',
                title: 'Toque em Sign in',
                description: 'O link confirma seu e-mail com segurança.',
              ),
              Divider(height: 1),
              _HandoffStep(
                number: '3',
                title: 'Volte para o QMath',
                description: 'Esta tela fechará quando o acesso for confirmado.',
              ),
            ],
          ),
        ),
        if (_error != null) ...[
          const SizedBox(height: 16),
          _ErrorNotice(message: _error!),
        ],
        const SizedBox(height: 14),
        Wrap(
          alignment: WrapAlignment.center,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton(
              onPressed: _busy || _resendSeconds > 0 ? null : _sendLink,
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
        const SizedBox(height: 6),
        Text(
          'O link é de uso único e expira automaticamente. Confira também a caixa de spam.',
          textAlign: TextAlign.center,
          style: Theme.of(context).textTheme.bodySmall?.copyWith(
            color: context.textSecondary,
            height: 1.5,
          ),
        ),
        if (_busy) ...[
          const SizedBox(height: 12),
          const Center(
            child: SizedBox(
              width: 180,
              child: LinearProgressIndicator(minHeight: 3),
            ),
          ),
        ],
      ],
    ),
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

class _PrivacyNote extends StatelessWidget {
  const _PrivacyNote();

  @override
  Widget build(BuildContext context) => Row(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Icon(
        Icons.shield_outlined,
        size: 23,
        color: context.isDarkTheme ? AppTheme.greenBright : AppTheme.green,
      ),
      const SizedBox(width: 11),
      Expanded(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Privado por padrão',
              style: Theme.of(context).textTheme.titleSmall,
            ),
            const SizedBox(height: 4),
            Text(
              'Seu e-mail é usado apenas para autenticação. Progresso e ranking ficam neste aparelho.',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                color: context.textSecondary,
                height: 1.5,
              ),
            ),
          ],
        ),
      ),
    ],
  );
}

class _HandoffStep extends StatelessWidget {
  const _HandoffStep({
    required this.number,
    required this.title,
    required this.description,
  });

  final String number;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(vertical: 14),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AppIconBadge(label: number, size: 36, color: AppTheme.primary),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: Theme.of(context).textTheme.titleSmall),
              const SizedBox(height: 4),
              Text(
                description,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: context.textSecondary,
                  height: 1.45,
                ),
              ),
            ],
          ),
        ),
      ],
    ),
  );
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
