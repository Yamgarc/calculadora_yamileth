import 'package:flutter/material.dart';
import 'dart:async';
import 'package:math_expressions/math_expressions.dart';

void main() => runApp(CalculadoraApp());

class CalculadoraApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData.dark().copyWith(scaffoldBackgroundColor: Colors.black),
      home: SplashScreen(),
    );
  }
}

class SplashScreen extends StatefulWidget {
  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    Timer(Duration(seconds: 4), () => Navigator.pushReplacement(
      context, MaterialPageRoute(builder: (context) => CalculadoraCientifica())));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        width: double.infinity,
        decoration: BoxDecoration(
          gradient: LinearGradient(colors: [Color(0xFF1e3c72), Color(0xFF2a5298)], begin: Alignment.topLeft),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Image.asset(
              'assets/logo_plantel.png', 
              height: 120, // Un poco más pequeña para dar espacio
              fit: BoxFit.contain,
              errorBuilder: (context, error, stackTrace) => Icon(Icons.school, size: 70, color: Colors.white),
            ),
            SizedBox(height: 20),
            Text("Yamileth Reyes García", style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: Colors.white)),
            Text("6A • PROGRAMACIÓN", style: TextStyle(fontSize: 15, color: Colors.white70, letterSpacing: 2)),
            SizedBox(height: 10),
            Text("Vespertino", style: TextStyle(color: Colors.white54, fontSize: 12)),
            SizedBox(height: 30),
            CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
          ],
        ),
      ),
    );
  }
}

class CalculadoraCientifica extends StatefulWidget {
  @override
  _CalculadoraCientificaState createState() => _CalculadoraCientificaState();
}

class _CalculadoraCientificaState extends State<CalculadoraCientifica> {
  String equation = "0";
  String result = "0";
  List<String> history = [];

  final List<String> buttons = [
    'sin', 'cos', 'tan', 'π',
    '(', ')', 'e', '^',
    'AC', '⌫', '%', '÷',
    '7', '8', '9', '×',
    '4', '5', '6', '-',
    '1', '2', '3', '+',
  ];

  void buttonPressed(String text) {
    setState(() {
      if (text == "AC") {
        equation = "0";
        result = "0";
      } else if (text == "⌫") {
        equation = equation.length > 1 ? equation.substring(0, equation.length - 1) : "0";
      } else if (text == "=") {
        try {
          String finalExp = equation.replaceAll('×', '*').replaceAll('÷', '/').replaceAll('π', '3.14159').replaceAll('e', '2.71828');
          Parser p = Parser();
          Expression exp = p.parse(finalExp);
          ContextModel cm = ContextModel();
          double eval = exp.evaluate(EvaluationType.REAL, cm);
          result = eval.toStringAsFixed(eval.truncateToDouble() == eval ? 0 : 4);
          history.insert(0, "$equation = $result");
        } catch (e) {
          result = "Error";
        }
      } else {
        if (equation == "0") equation = text;
        else equation += text;
      }
    });
  }

  Color getBtnBg(String text) {
    if (text == 'AC' || text == '⌫' || text == '%') return Colors.grey[400]!;
    if (text == '÷' || text == '×' || text == '-' || text == '+') return Colors.orange;
    if (RegExp(r'[0-9]').hasMatch(text)) return Color(0xFF333333);
    return Colors.white10;
  }

  @override
  Widget build(BuildContext context) {
    double screenHeight = MediaQuery.of(context).size.height;
    double screenWidth = MediaQuery.of(context).size.width;
    // Un poco más compacto para web
    double calculatorWidth = screenWidth > 380 ? 360 : screenWidth;
    // Altura de display fija
    double displayHeight = screenHeight * 0.16;
    
    return Scaffold(
      appBar: AppBar(
        title: Text("Yamileth Reyes García - 6A", style: TextStyle(fontSize: 12, color: Colors.grey)),
        backgroundColor: Colors.black,
        elevation: 0,
        toolbarHeight: 35, 
        actions: [IconButton(icon: Icon(Icons.history, size: 18, color: Colors.blueAccent), onPressed: _showHistory)],
      ),
      body: Column(
        children: [
          // Pantalla de resultados con altura controlada
          Container(
            height: displayHeight,
            padding: EdgeInsets.symmetric(horizontal: 20, vertical: 8),
            alignment: Alignment.bottomRight,
            color: Colors.black, // Aseguramos fondo negro puro
            child: Column(
              mainAxisAlignment: MainAxisAlignment.end,
              crossAxisAlignment: CrossAxisAlignment.end,
              mainAxisSize: MainAxisSize.min, // Importante para controlar altura
              children: [
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Text(equation, style: TextStyle(fontSize: 18, color: Colors.white60)),
                ),
                // --- SOLUCIÓN: Usamos ConstrainedBox ---
                ConstrainedBox(
                  constraints: BoxConstraints(
                    // Obligamos a que el texto de resultado no sea más alto que el display
                    maxHeight: displayHeight * 0.7, 
                  ),
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(
                      result, 
                      style: TextStyle(
                        fontSize: 45, // Un poco más pequeña
                        fontWeight: FontWeight.w300,
                        height: 1.0, // Altura de línea compacta
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          
          // Área de botones con scroll automático
          Expanded(
            child: SingleChildScrollView(
              physics: BouncingScrollPhysics(),
              child: Center(
                child: Container(
                  width: calculatorWidth,
                  padding: EdgeInsets.fromLTRB(10, 5, 10, 15),
                  child: Column(
                    children: [
                      GridView.builder(
                        shrinkWrap: true,
                        physics: NeverScrollableScrollPhysics(),
                        itemCount: buttons.length,
                        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 4,
                          mainAxisSpacing: 8,
                          crossAxisSpacing: 8,
                        ),
                        itemBuilder: (context, index) {
                          String text = buttons[index];
                          return Container(
                            decoration: BoxDecoration(color: getBtnBg(text), shape: BoxShape.circle),
                            child: TextButton(
                              onPressed: () => buttonPressed(text),
                              child: Text(text, style: TextStyle(fontSize: 16, color: text == 'AC' || text == '⌫' || text == '%' ? Colors.black : Colors.white)),
                            ),
                          );
                        },
                      ),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Expanded(
                            flex: 2,
                            child: Container(
                              height: (calculatorWidth - 60) / 4.8, // Botones ligeramente más compactos
                              margin: EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(color: Color(0xFF333333), borderRadius: BorderRadius.circular(50)),
                              child: TextButton(
                                onPressed: () => buttonPressed('0'),
                                child: Padding(
                                  padding: EdgeInsets.only(left: 20),
                                  child: Align(alignment: Alignment.centerLeft, child: Text('0', style: TextStyle(fontSize: 18, color: Colors.white))),
                                ),
                              ),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: (calculatorWidth - 60) / 4.8,
                              margin: EdgeInsets.only(right: 8),
                              decoration: BoxDecoration(color: Color(0xFF333333), shape: BoxShape.circle),
                              child: TextButton(onPressed: () => buttonPressed('.'), child: Text('.', style: TextStyle(fontSize: 18, color: Colors.white))),
                            ),
                          ),
                          Expanded(
                            child: Container(
                              height: (calculatorWidth - 60) / 4.8,
                              decoration: BoxDecoration(color: Colors.orange, shape: BoxShape.circle),
                              child: TextButton(onPressed: () => buttonPressed('='), child: Text('=', style: TextStyle(fontSize: 18, color: Colors.white))),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _showHistory() {
    showModalBottomSheet(
      context: context,
      backgroundColor: Color(0xFF1C1C1E),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (context) => ListView.builder(
        itemCount: history.length,
        itemBuilder: (context, i) => ListTile(
          title: Text(history[i], style: TextStyle(color: Colors.white)),
          leading: Icon(Icons.restore, color: Colors.blueAccent),
        ),
      ),
    );
  }
}