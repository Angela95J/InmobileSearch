import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../../../providers/chat_reportes_provider.dart';
import '../../../widgets/chat/mensaje_chat_widget.dart';
import '../../../widgets/chat/input_chat_widget.dart';
import '../../../widgets/chat/sugerencias_inicio_widget.dart';

/// Pantalla principal del chat de reportes IA
class ChatReportesScreen extends StatefulWidget {
  final int userId;

  const ChatReportesScreen({
    Key? key,
    required this.userId,
  }) : super(key: key);

  @override
  State<ChatReportesScreen> createState() => _ChatReportesScreenState();
}

class _ChatReportesScreenState extends State<ChatReportesScreen> {
  final ScrollController _scrollController = ScrollController();
  final TextEditingController _messageController = TextEditingController();

  @override
  void initState() {
    super.initState();
    // Iniciar nueva sesión al entrar
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<ChatReportesProvider>().iniciarNuevaSesion(widget.userId);
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _messageController.dispose();
    super.dispose();
  }

  void _scrollToBottom() {
    if (_scrollController.hasClients) {
      Future.delayed(const Duration(milliseconds: 300), () {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      });
    }
  }

  Future<void> _enviarMensaje(String texto) async {
    if (texto.trim().isEmpty) return;

    _messageController.clear();
    await context.read<ChatReportesProvider>().enviarMensaje(
          widget.userId,
          texto,
        );
    _scrollToBottom();
  }

  void _usarSugerencia(String sugerencia) {
    _enviarMensaje(sugerencia);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Asistente de Reportes IA'),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: () {
              context.read<ChatReportesProvider>().limpiarChat();
              context.read<ChatReportesProvider>().iniciarNuevaSesion(widget.userId);
            },
            tooltip: 'Nueva conversación',
          ),
        ],
      ),
      body: Consumer<ChatReportesProvider>(
        builder: (context, provider, child) {
          final mensajes = provider.mensajes;

          return Column(
            children: [
              // Área de mensajes
              Expanded(
                child: mensajes.isEmpty
                    ? SugerenciasInicioWidget(
                        onSugerenciaSeleccionada: _usarSugerencia,
                      )
                    : ListView.builder(
                        controller: _scrollController,
                        padding: const EdgeInsets.all(16),
                        itemCount: mensajes.length,
                        itemBuilder: (context, index) {
                          return MensajeChatWidget(
                            mensaje: mensajes[index],
                          );
                        },
                      ),
              ),

              // Indicador de "escribiendo..."
              if (provider.esperandoRespuesta)
                Container(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    children: [
                      const CircleAvatar(
                        backgroundColor: Colors.blue,
                        child: Icon(Icons.smart_toy, color: Colors.white),
                      ),
                      const SizedBox(width: 12),
                      const Text('El asistente está pensando'),
                      const SizedBox(width: 8),
                      const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      ),
                    ],
                  ),
                ),

              // Input de mensaje
              InputChatWidget(
                controller: _messageController,
                onEnviar: _enviarMensaje,
                habilitado: !provider.esperandoRespuesta,
              ),
            ],
          );
        },
      ),
    );
  }
}
