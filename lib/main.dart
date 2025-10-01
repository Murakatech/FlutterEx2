import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Contador Inteligente',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
        useMaterial3: true,
      ),
      home: const MyHomePage(title: 'Contador Inteligente'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});

  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> with TickerProviderStateMixin {
  int _counter = 0;
  late AnimationController _pulseController;
  late AnimationController _bounceController;
  late AnimationController _superController;
  late Animation<double> _pulseAnimation;
  late Animation<double> _bounceAnimation;
  late Animation<double> _superScaleAnimation;
  late Animation<double> _superRotationAnimation;
  bool _showSuperAnimation = false;
  bool _showSpecialMessage = false;

  @override
  void initState() {
    super.initState();
    
    // Controlador para animação de pulso (marcos 10 e 50)
    _pulseController = AnimationController(
      duration: const Duration(milliseconds: 800),
      vsync: this,
    );
    _pulseAnimation = Tween<double>(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _pulseController, curve: Curves.elasticOut),
    );

    // Controlador para animação de bounce
    _bounceController = AnimationController(
      duration: const Duration(milliseconds: 600),
      vsync: this,
    );
    _bounceAnimation = Tween<double>(begin: 1.0, end: 1.2).animate(
      CurvedAnimation(parent: _bounceController, curve: Curves.bounceOut),
    );

    // Controlador para super animação (marco 100)
    _superController = AnimationController(
      duration: const Duration(milliseconds: 2000),
      vsync: this,
    );
    _superScaleAnimation = Tween<double>(begin: 1.0, end: 1.5).animate(
      CurvedAnimation(parent: _superController, curve: Curves.elasticOut),
    );
    _superRotationAnimation = Tween<double>(begin: 0.0, end: 2.0).animate(
      CurvedAnimation(parent: _superController, curve: Curves.easeInOut),
    );
  }

  @override
  void dispose() {
    _pulseController.dispose();
    _bounceController.dispose();
    _superController.dispose();
    super.dispose();
  }

  // Função para obter a cor do número baseada no valor
  Color _getCounterColor() {
    if (_counter == 0) {
      return Colors.red.shade600;
    } else {
      return Colors.green.shade600;
    }
  }

  // Função para verificar se passou por um marco
  bool _passedThroughMilestone(int oldValue, int newValue, int milestone) {
    return (oldValue < milestone && newValue >= milestone) ||
           (oldValue > milestone && newValue <= milestone);
  }

  // Função para executar animações baseadas no marco
  void _triggerMilestoneAnimation(int oldValue, int newValue) {
    // Verifica se passou pelo marco 100
    if (_passedThroughMilestone(oldValue, newValue, 100)) {
      // Super animação para 100
      setState(() {
        _showSuperAnimation = true;
      });
      _superController.forward().then((_) {
        _superController.reverse().then((_) {
          setState(() {
            _showSuperAnimation = false;
          });
        });
      });
    }
    
    // Verifica se passou pelos marcos 10 ou 50
    if (_passedThroughMilestone(oldValue, newValue, 10) || 
        _passedThroughMilestone(oldValue, newValue, 50)) {
      // Animação elegante para 10 e 50
      _pulseController.forward().then((_) {
        _pulseController.reverse();
      });
      _bounceController.forward().then((_) {
        _bounceController.reverse();
      });
    }
  }

  // Função para incrementar o contador
  void _incrementCounter(int value) {
    int oldValue = _counter;
    setState(() {
      _counter += value;
    });

    // Vibração háptica quando passa por marcos especiais
    if (_passedThroughMilestone(oldValue, _counter, 10) ||
        _passedThroughMilestone(oldValue, _counter, 50) ||
        _passedThroughMilestone(oldValue, _counter, 100)) {
      HapticFeedback.mediumImpact();
    }

    // Executa animações de marco
    _triggerMilestoneAnimation(oldValue, _counter);

    // Mensagem especial quando passa pelo 100
    if (_passedThroughMilestone(oldValue, _counter, 100) && _counter >= 100) {
      setState(() {
        _showSpecialMessage = true;
      });
      // Remove a mensagem após 3 segundos
      Future.delayed(const Duration(seconds: 3), () {
        if (mounted) {
          setState(() {
            _showSpecialMessage = false;
          });
        }
      });
    }
  }

  // Função para decrementar o contador
  void _decrementCounter(int value) {
    int oldValue = _counter;
    setState(() {
      if (_counter >= value) {
        _counter -= value;
      } else {
        _counter = 0; // Não permite números negativos
      }
    });

    // Vibração háptica quando passa por marcos especiais (decremento)
    if (_passedThroughMilestone(oldValue, _counter, 10) ||
        _passedThroughMilestone(oldValue, _counter, 50) ||
        _passedThroughMilestone(oldValue, _counter, 100)) {
      HapticFeedback.mediumImpact();
    }

    // Executa animações de marco (decremento)
    _triggerMilestoneAnimation(oldValue, _counter);
  }

  // Função para resetar o contador
  void _resetCounter() {
    setState(() {
      _counter = 0;
      _showSpecialMessage = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.deepPurple,
        foregroundColor: Colors.white,
        title: Text(widget.title),
        elevation: 4,
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              Colors.deepPurple.shade50,
              Colors.white,
            ],
          ),
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Valor atual do contador:',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.w500),
              ),
              const SizedBox(height: 30),
              // Container principal do contador com animações
              Container(
                padding: const EdgeInsets.all(30),
                margin: const EdgeInsets.symmetric(horizontal: 20),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.grey.withOpacity(0.3),
                      spreadRadius: 5,
                      blurRadius: 15,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    const Text(
                      'Contador:',
                      style: TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.w500,
                        color: Colors.grey,
                      ),
                    ),
                    const SizedBox(height: 10),
                    
                    // Número do contador com animações
                    Stack(
                      alignment: Alignment.center,
                      children: [
                        // Animação normal (marcos 10 e 50)
                        AnimatedBuilder(
                          animation: _pulseAnimation,
                          builder: (context, child) {
                            return AnimatedBuilder(
                              animation: _bounceAnimation,
                              builder: (context, child) {
                                return Transform.scale(
                                  scale: _pulseAnimation.value * _bounceAnimation.value,
                                  child: Text(
                                    '$_counter',
                                    style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                      fontSize: 72,
                                      fontWeight: FontWeight.bold,
                                      color: _getCounterColor(),
                                    ),
                                  ),
                                );
                              },
                            );
                          },
                        ),
                        
                        // Super animação para marco 100
                        if (_showSuperAnimation)
                          AnimatedBuilder(
                            animation: _superController,
                            builder: (context, child) {
                              return Transform.scale(
                                scale: _superScaleAnimation.value,
                                child: Transform.rotate(
                                  angle: _superRotationAnimation.value * 3.14159,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      shape: BoxShape.circle,
                                      gradient: RadialGradient(
                                        colors: [
                                          Colors.yellow.withOpacity(0.8),
                                          Colors.orange.withOpacity(0.6),
                                          Colors.red.withOpacity(0.4),
                                          Colors.transparent,
                                        ],
                                      ),
                                    ),
                                    child: Padding(
                                      padding: const EdgeInsets.all(40),
                                      child: Text(
                                        '$_counter',
                                        style: Theme.of(context).textTheme.headlineLarge?.copyWith(
                                          fontSize: 72,
                                          fontWeight: FontWeight.bold,
                                          color: Colors.white,
                                          shadows: [
                                            Shadow(
                                              color: Colors.black.withOpacity(0.5),
                                              offset: const Offset(2, 2),
                                              blurRadius: 4,
                                            ),
                                          ],
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              );
                            },
                          ),
                      ],
                    ),
                  ],
                ),
              ),
              if (_showSpecialMessage)
                Container(
                  margin: const EdgeInsets.only(top: 20),
                  padding: const EdgeInsets.all(15),
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      colors: [Colors.amber, Colors.orange],
                    ),
                    borderRadius: BorderRadius.circular(15),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.orange.withOpacity(0.3),
                        spreadRadius: 2,
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: const Text(
                    '🎉 Parabéns! Você chegou a 100! 🎉',
                    style: TextStyle(
                      fontSize: 18, 
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                ),
              const SizedBox(height: 40),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  _buildButton(-5, '-5', Colors.red.shade400, Icons.remove_circle),
                  const SizedBox(width: 15),
                  _buildButton(-1, '-1', Colors.orange.shade400, Icons.remove),
                  const SizedBox(width: 15),
                  _buildButton(1, '+1', Colors.green.shade400, Icons.add),
                  const SizedBox(width: 15),
                  _buildButton(5, '+5', Colors.blue.shade400, Icons.add_circle),
                ],
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _resetCounter,
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text(
                  'Resetar', 
                  style: TextStyle(fontSize: 18, color: Colors.white),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.grey.shade600,
                  padding: const EdgeInsets.symmetric(horizontal: 30, vertical: 15),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(25),
                  ),
                  elevation: 5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildButton(int value, String label, Color color, IconData icon) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: color.withOpacity(0.3),
            spreadRadius: 1,
            blurRadius: 6,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: ElevatedButton(
        onPressed: () {
          if (value > 0) {
            _incrementCounter(value);
          } else {
            _decrementCounter(value.abs());
          }
        },
        style: ElevatedButton.styleFrom(
          backgroundColor: color,
          foregroundColor: Colors.white,
          padding: const EdgeInsets.symmetric(vertical: 15, horizontal: 20),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          elevation: 0,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 24),
            const SizedBox(height: 4),
            Text(
              label, 
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.bold),
            ),
          ],
        ),
      ),
    );
  }
}
