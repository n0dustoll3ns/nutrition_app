import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:nutrition_app/ui/screens/auth/vm.dart';

class AuthView extends StatefulWidget {
  const AuthView({super.key});

  @override
  State<AuthView> createState() => _AuthViewState();
}

class _AuthViewState extends State<AuthView> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final _loginFormKey = GlobalKey<FormState>();
  final _registerFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => AuthViewModel(diManager: context.read()),
      child: Consumer<AuthViewModel>(
        builder: (context, viewModel, child) {
          return Scaffold(
            body: SafeArea(
              child: Padding(
                padding: const EdgeInsets.all(24.0),
                child: Column(
                  children: [
                    const SizedBox(height: 40),
                    Text(
                      'Nutrition App',
                      style: Theme.of(
                        context,
                      ).textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary),
                    ),
                    const SizedBox(height: 8),
                    Text(
                      'Следите за своим питанием',
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
                    ),
                    const SizedBox(height: 32),
                    TabBar(
                      controller: _tabController,
                      tabs: const [
                        Tab(text: 'Вход'),
                        Tab(text: 'Регистрация'),
                      ],
                    ),
                    const SizedBox(height: 24),
                    Expanded(
                      child: TabBarView(
                        controller: _tabController,
                        children: [
                          // Вкладка входа
                          _buildLoginForm(context, viewModel),
                          // Вкладка регистрации
                          _buildRegisterForm(context, viewModel),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildLoginForm(BuildContext context, AuthViewModel viewModel) {
    return Form(
      key: _loginFormKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 5),
        child: Column(
          children: [
            TextFormField(
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email), border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
              validator: viewModel.validateLoginEmail,
              onChanged: viewModel.setLoginEmail,
              initialValue: viewModel.loginEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Пароль', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()),
              obscureText: true,
              validator: viewModel.validateLoginPassword,
              onChanged: viewModel.setLoginPassword,
              initialValue: viewModel.loginPassword,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: viewModel.isLoading ? null : () => _performLogin(context, viewModel),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: viewModel.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Войти', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 16),
            TextButton(onPressed: viewModel.forgotPassword, child: const Text('Забыли пароль?')),
          ],
        ),
      ),
    );
  }

  Widget _buildRegisterForm(BuildContext context, AuthViewModel viewModel) {
    return Form(
      key: _registerFormKey,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(vertical: 5),
        child: Column(
          children: [
            Row(
              children: [
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Имя', prefixIcon: Icon(Icons.person), border: OutlineInputBorder()),
                    validator: viewModel.validateRegisterFirstName,
                    onChanged: viewModel.setRegisterFirstName,
                    initialValue: viewModel.registerFirstName,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: TextFormField(
                    decoration: const InputDecoration(labelText: 'Фамилия', prefixIcon: Icon(Icons.person_outline), border: OutlineInputBorder()),
                    validator: viewModel.validateRegisterLastName,
                    onChanged: viewModel.setRegisterLastName,
                    initialValue: viewModel.registerLastName,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.email), border: OutlineInputBorder()),
              keyboardType: TextInputType.emailAddress,
              validator: viewModel.validateRegisterEmail,
              onChanged: viewModel.setRegisterEmail,
              initialValue: viewModel.registerEmail,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Пароль', prefixIcon: Icon(Icons.lock), border: OutlineInputBorder()),
              obscureText: true,
              validator: viewModel.validateRegisterPassword,
              onChanged: viewModel.setRegisterPassword,
              initialValue: viewModel.registerPassword,
            ),
            const SizedBox(height: 16),
            TextFormField(
              decoration: const InputDecoration(labelText: 'Подтвердите пароль', prefixIcon: Icon(Icons.lock_outline), border: OutlineInputBorder()),
              obscureText: true,
              validator: viewModel.validateConfirmPassword,
              onChanged: viewModel.setConfirmPassword,
              initialValue: viewModel.confirmPassword,
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: viewModel.isLoading ? null : () => _performRegister(context, viewModel),
                style: ElevatedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 16)),
                child: viewModel.isLoading
                    ? const SizedBox(height: 20, width: 20, child: CircularProgressIndicator(strokeWidth: 2))
                    : const Text('Зарегистрироваться', style: TextStyle(fontSize: 16)),
              ),
            ),
            const SizedBox(height: 16),
            Text(
              'Регистрируясь, вы соглашаетесь с условиями использования',
              style: Theme.of(context).textTheme.bodySmall?.copyWith(color: Theme.of(context).colorScheme.onSurfaceVariant),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }

  Future<void> _performLogin(BuildContext context, AuthViewModel viewModel) async {
    if (_loginFormKey.currentState!.validate()) {
      await viewModel.login();
    }
  }

  Future<void> _performRegister(BuildContext context, AuthViewModel viewModel) async {
    if (_registerFormKey.currentState!.validate()) {
      await viewModel.register();
    }
  }
}
