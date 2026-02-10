import 'package:flutter/material.dart';

class MyButton extends StatefulWidget {
  final String buttonText;
  final Color backgroundColor;
  final Color textColor;
  final VoidCallback? onTap;

  const MyButton({
    super.key,
    required this.buttonText,
    required this.backgroundColor,
    required this.textColor,
    this.onTap,
  });

  @override
  State<MyButton> createState() => _MyButtonState();
}

class _MyButtonState extends State<MyButton> {
  bool _isPressed = false;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      // 使用 behavior 确保点击区域精准
      behavior: HitTestBehavior.opaque,
      onTapDown: (_) => setState(() => _isPressed = true),
      onTapUp: (_) => setState(() => _isPressed = false),
      onTapCancel: () => setState(() => _isPressed = false),
      onTap: widget.onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 80), // 稍微快一点，更干脆
        curve: Curves.easeOut,
        margin: EdgeInsets.fromLTRB(
          8,
          _isPressed ? 11 : 8, // 按下时，顶部间距变大
          8,
          _isPressed ? 5 : 8,  // 按下时，底部间距变小，实现下沉感
        ),
        decoration: BoxDecoration(
          color: widget.backgroundColor,
          borderRadius: BorderRadius.circular(18),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              // 按下时阴影几乎消失，没按下时有 5 像素厚度
              offset: Offset(0, _isPressed ? 1 : 5),
              blurRadius: 0,
            ),
          ],
        ),
        child: Center(
          child: Text(
            widget.buttonText,
            style: TextStyle(
              fontSize: 26,
              fontWeight: FontWeight.bold,
              color: widget.textColor,
            ),
          ),
        ),
      ),
    );
  }
}