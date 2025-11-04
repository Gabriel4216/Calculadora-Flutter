import 'package:flutter/material.dart';

class CalculadoraScreen extends StatefulWidget {
  const CalculadoraScreen({super.key});

  @override
  State<CalculadoraScreen> createState() => _CalculadoraScreenState();
}

class _CalculadoraScreenState extends State<CalculadoraScreen> {
  String expressao = '';
  String resultado = '';

  void addValue(String value) {
    setState(() {
      expressao += value;
    });
  }

  void limpar() {
    setState(() {
      expressao = '';
      resultado = '';
    });
  }

  void backspace() {
    setState(() {
      if (expressao.isNotEmpty) {
        expressao = expressao.substring(0, expressao.length - 1);
      }
    });
  }

  void calcular() {
    try {
      final res = _calcularExpressao(expressao);
      setState(() {
        resultado = res.toString();
      });
    } catch (e) {
      setState(() {
        resultado = 'Erro';
      });
    }
  }

  double _calcularExpressao(String exp) {
    exp = exp.replaceAll('x', '*').replaceAll('÷', '/');
    List<String> tokens = _tokenizar(exp);
    List<String> posfixa = _paraNotacaoPosfixa(tokens);
    return _avaliarPosfixa(posfixa);
  }

  List<String> _tokenizar(String exp) {
    List<String> tokens = [];
    String numero = '';
    for (int i = 0; i < exp.length; i++) {
      String c = exp[i];
      if ('0123456789.'.contains(c)) {
        numero += c;
      } else if ('+-*/'.contains(c)) {
        if (numero.isNotEmpty) {
          tokens.add(numero);
          numero = '';
        }
        tokens.add(c);
      }
    }
    if (numero.isNotEmpty) tokens.add(numero);
    return tokens;
  }

  int _prioridade(String op) {
    if (op == '+' || op == '-') return 1;
    if (op == '*' || op == '/') return 2;
    return 0;
  }

  List<String> _paraNotacaoPosfixa(List<String> tokens) {
    List<String> saida = [];
    List<String> pilha = [];

    for (var token in tokens) {
      if (double.tryParse(token) != null) {
        saida.add(token);
      } else {
        while (pilha.isNotEmpty &&
            _prioridade(pilha.last) >= _prioridade(token)) {
          saida.add(pilha.removeLast());
        }
        pilha.add(token);
      }
    }

    while (pilha.isNotEmpty) {
      saida.add(pilha.removeLast());
    }

    return saida;
  }

  double _avaliarPosfixa(List<String> posfixa) {
    List<double> pilha = [];

    for (var token in posfixa) {
      double? numero = double.tryParse(token);
      if (numero != null) {
        pilha.add(numero);
      } else {
        double b = pilha.removeLast();
        double a = pilha.removeLast();
        switch (token) {
          case '+':
            pilha.add(a + b);
            break;
          case '-':
            pilha.add(a - b);
            break;
          case '*':
            pilha.add(a * b);
            break;
          case '/':
            pilha.add(a / b);
            break;
        }
      }
    }

    return pilha.last;
  }

  Widget botao(String texto, {Color? cor, Function()? onPressed}) {
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: FloatingActionButton(
          heroTag: texto,
          backgroundColor: cor ?? const Color(0xFFE0E0E0),
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
          onPressed: onPressed,
          child: Text(
            texto,
            style: const TextStyle(
              fontSize: 24,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F5F5),
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Container(
              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(horizontal: 20, vertical: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    expressao,
                    style: const TextStyle(
                      fontSize: 36,
                      color: Colors.black54,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    resultado,
                    style: const TextStyle(
                      fontSize: 42,
                      color: Colors.black,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ],
              ),
            ),
            const Divider(thickness: 1),
            Row(
              children: [
                botao('C', cor: Colors.red[300], onPressed: limpar),
                botao('⌫', cor: Colors.orange[300], onPressed: backspace),
                botao('÷', cor: Colors.blue[200], onPressed: () => addValue('÷')),
                botao('x', cor: Colors.blue[200], onPressed: () => addValue('x')),
              ],
            ),
            Row(
              children: [
                botao('7', onPressed: () => addValue('7')),
                botao('8', onPressed: () => addValue('8')),
                botao('9', onPressed: () => addValue('9')),
                botao('-', cor: Colors.blue[200], onPressed: () => addValue('-')),
              ],
            ),
            Row(
              children: [
                botao('4', onPressed: () => addValue('4')),
                botao('5', onPressed: () => addValue('5')),
                botao('6', onPressed: () => addValue('6')),
                botao('+', cor: Colors.blue[200], onPressed: () => addValue('+')),
              ],
            ),
            Row(
              children: [
                botao('1', onPressed: () => addValue('1')),
                botao('2', onPressed: () => addValue('2')),
                botao('3', onPressed: () => addValue('3')),
                botao('=', cor: Colors.green[400], onPressed: calcular),
              ],
            ),
            Row(
              children: [
                botao('0', onPressed: () => addValue('0')),
                botao('.', onPressed: () => addValue('.')),
                const Spacer(),
                const Spacer(),
              ],
            ),
            const SizedBox(height: 12),
          ],
        ),
      ),
    );
  }
}
