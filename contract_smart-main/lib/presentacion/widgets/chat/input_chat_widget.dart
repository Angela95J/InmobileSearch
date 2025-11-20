import 'package:flutter/material.dart';

/// Widget de input para el chat de reportes
class InputChatWidget extends StatelessWidget {
  final TextEditingController controller;
  final Function(String) onEnviar;
  final bool habilitado;

  const InputChatWidget({
    Key? key,
    required this.controller,
    required this.onEnviar,
    this.habilitado = true,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.2),
            spreadRadius: 1,
            blurRadius: 3,
            offset: const Offset(0, -1),
          ),
        ],
      ),
      child: Row(
        children: [
          Expanded(
            child: TextField(
              controller: controller,
              enabled: habilitado,
              decoration: InputDecoration(
                hintText: 'Escribe tu pregunta...',
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                contentPadding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
              ),
              maxLines: null,
              textInputAction: TextInputAction.send,
              onSubmitted: habilitado ? onEnviar : null,
            ),
          ),
          const SizedBox(width: 8),
          FloatingActionButton(
            onPressed: habilitado
                ? () => onEnviar(controller.text)
                : null,
            mini: true,
            child: const Icon(Icons.send),
          ),
        ],
      ),
    );
  }
}
