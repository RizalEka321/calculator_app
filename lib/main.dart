import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await SystemChrome.setPreferredOrientations([
    DeviceOrientation.portraitUp,
    DeviceOrientation.portraitDown,
  ]);

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
      statusBarBrightness: Brightness.light,
    ),
  );

  SystemChrome.setEnabledSystemUIMode(
    SystemUiMode.manual,
    overlays: SystemUiOverlay.values,
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Calculator',

      themeMode: ThemeMode.system,

      theme: ThemeData(
        brightness: Brightness.light,
        scaffoldBackgroundColor: Colors.white,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.blue,
          brightness: Brightness.light,
        ),
      ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.dark,
        ),
      ),

      home: const MyHomePage(title: 'Calculator'),
    );
  }
}

class MyHomePage extends StatefulWidget {
  const MyHomePage({super.key, required this.title});
  final String title;

  @override
  State<MyHomePage> createState() => _MyHomePageState();
}

class _MyHomePageState extends State<MyHomePage> {
  String history = "";
  String display = "0";
  double? firstNumber;
  String? operator;
  bool shouldReset = false;

  String clean(double value) {
    String text;
    if (value % 1 == 0) {
      text = value.toInt().toString();
    } else {
      text = value.toString();
    }
    return text.replaceAll(".", ",");
  }

  void onButtonPressed(String value) {
    setState(() {
      if (value == "AC") {
        history = "";
        display = "0";
        firstNumber = null;
        operator = null;
        shouldReset = false;
        return;
      }

      if (value == "⌫") {
        if (display.length > 1) {
          display = display.substring(0, display.length - 1);
        } else {
          display = "0";
        }
        return;
      }

      if (value == "±") {
        if (display != "0") {
          if (display.startsWith("-")) {
            display = display.substring(1);
          } else {
            display = "-$display";
          }
        }
        return;
      }

      if (value == "%") {
        double num = double.tryParse(display.replaceAll(",", ".")) ?? 0;
        display = clean(num / 100);
        return;
      }

      if (["÷", "×", "−", "+"].contains(value)) {
        history = "$display $value";
        firstNumber = double.tryParse(display.replaceAll(",", "."));
        operator = value;
        shouldReset = true;
        return;
      }

      if (value == "=") {
        if (firstNumber != null && operator != null) {
          double second = double.tryParse(display.replaceAll(",", ".")) ?? 0;
          double result = 0;

          switch (operator) {
            case "+":
              result = firstNumber! + second;
              break;
            case "−":
              result = firstNumber! - second;
              break;
            case "×":
              result = firstNumber! * second;
              break;
            case "÷":
              result = second == 0 ? 0 : firstNumber! / second;
              break;
          }

          history = "${clean(firstNumber!)} $operator ${clean(second)}";
          display = clean(result);

          operator = null;
          firstNumber = null;
          shouldReset = true;
        }
        return;
      }

      if (shouldReset) {
        display = (value == ",") ? "0," : value;
        shouldReset = false;
      } else {
        String digitsOnly = display.replaceAll(RegExp(r'[^0-9]'), '');
        if (digitsOnly.length >= 18 && value != ",") return;
        if (value == "," && display.contains(",")) return;

        if (display == "0" && value != ",") {
          display = value;
        } else {
          display += value;
        }
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            // DISPLAY
            Container(
              padding: const EdgeInsets.all(25),
              alignment: Alignment.bottomRight,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Text(
                    history,
                    style: TextStyle(
                      color: isDark ? Colors.white54 : Colors.black54,
                      fontSize: 28,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    display,
                    maxLines: 2,
                    softWrap: true,
                    overflow: TextOverflow.ellipsis,
                    textAlign: TextAlign.right,
                    style: TextStyle(
                      color: isDark ? Colors.white : Colors.black,
                      fontSize: 60,
                      fontWeight: FontWeight.w300,
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 20),

            // BUTTONS
            Expanded(
              flex: 0,
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 10),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  border: Border(
                    top: BorderSide(
                      color: isDark
                          ? const Color(0xFF333333)
                          : Colors.grey[300]!,
                      width: 1.0,
                    ),
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.15),
                      offset: const Offset(0, -4),
                      blurRadius: 12,
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    buildButtonRow(["AC", "±", "%", "÷"]),
                    buildButtonRow(["7", "8", "9", "×"]),
                    buildButtonRow(["4", "5", "6", "−"]),
                    buildButtonRow(["1", "2", "3", "+"]),
                    buildButtonRow(["⌫", "0", ",", "="]),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// ROW BUILDER
  Widget buildButtonRow(List<String> buttons, {bool isLast = false}) {
    bool isDark = Theme.of(context).brightness == Brightness.dark;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: buttons.map((text) {
        bool isOperator = ["÷", "×", "−", "+", "="].contains(text);

        return CalculatorButton(
          text: text,
          width: isLast && text == "0" ? 160 : 75,
          background: isOperator
              ? Colors.orange
              : (isDark ? Colors.grey[850]! : Colors.grey[300]!),
          textColor: isDark ? Colors.white : Colors.black,
          onTap: () => onButtonPressed(text),
        );
      }).toList(),
    );
  }
}

class CalculatorButton extends StatefulWidget {
  final String text;
  final double width;
  final Color background;
  final Color textColor;
  final Function() onTap;

  const CalculatorButton({
    super.key,
    required this.text,
    required this.width,
    required this.background,
    required this.textColor,
    required this.onTap,
  });

  @override
  State<CalculatorButton> createState() => _CalculatorButtonState();
}

class _CalculatorButtonState extends State<CalculatorButton> {
  double scale = 1.0;
  bool isPressed = false;

  void _onPress() {
    setState(() {
      scale = 0.95;
      isPressed = true;
    });

    Future.delayed(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      setState(() {
        scale = 1.0;
        isPressed = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTapDown: (_) => _onPress(),
      onTap: widget.onTap,
      child: AnimatedScale(
        scale: scale,
        duration: const Duration(milliseconds: 80),
        child: Container(
          margin: const EdgeInsets.all(8),
          width: widget.width,
          height: 75,
          decoration: BoxDecoration(
            color: isPressed
                ? widget.background.withOpacity(0.7)
                : widget.background,
            borderRadius: BorderRadius.circular(12),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.25),
                offset: const Offset(4, 4),
                blurRadius: 10,
              ),
            ],
          ),
          child: Center(
            child: Text(
              widget.text,
              style: TextStyle(fontSize: 25, color: widget.textColor),
            ),
          ),
        ),
      ),
    );
  }
}
