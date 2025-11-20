import 'package:flutter/material.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:provider/provider.dart';
// CAPA DE PRESENTACIÓN
import 'presentacion/providers/authenticated_provider.dart';
import 'presentacion/providers/blockchain_provider.dart';
import 'presentacion/providers/contrato_provider.dart';
import 'presentacion/providers/inmueble_provider.dart';
import 'presentacion/providers/mapa_provider.dart';
import 'presentacion/providers/pago_provider.dart';
import 'presentacion/providers/solicitud_alquiler_provider.dart';
import 'presentacion/providers/user_global_provider.dart';
import 'presentacion/providers/chat_reportes_provider.dart';
import 'presentacion/providers/dashboard_propietario_provider.dart';
import 'presentacion/screens/auth/login_screen.dart';
import 'presentacion/screens/auth/register_screen.dart';
import 'presentacion/screens/auth/edit_profile_screen.dart';
import 'presentacion/screens/home_cliente/home_cliente_screen.dart';
import 'presentacion/screens/home_propietario/home_propietario_screen.dart';
import 'presentacion/screens/inmueble/inmueble_screen.dart';
import 'presentacion/screens/mapa/mapa_inmuebles_screen.dart';
import 'presentacion/screens/visitante/home_visitante_screen.dart';
import 'presentacion/screens/notifications/notification_center_screen.dart';
import 'presentacion/screens/test/simple_map_test.dart';
import 'presentacion/screens/inmueble/solicitud_alquiler_screen.dart';
import 'negocio/models/inmueble_model.dart';

// CAPA DE DATOS
import 'datos/ApiService.dart';
import 'datos/UrlConfigProvider.dart';
import 'datos/notification_service.dart';
import 'datos/reverb_service.dart';
import 'package:overlay_support/overlay_support.dart'; 

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");

  // Blockchain se inicializa lazy (cuando se necesite por primera vez)
  // Usa ensureInitialized() automáticamente antes de cada operación

  // Initialize notification service
  final notificationService = NotificationService();
  final reverbService = ReverbService();
  await notificationService.initialize();

  // Create and initialize the UrlConfigProvider first (espera a que cargue SharedPreferences)
  final urlConfigProvider = await UrlConfigProvider.create();

  // Set it as the shared provider for ApiService
  ApiService.setSharedUrlConfigProvider(urlConfigProvider);

  // Initialize Reverb service
  await reverbService.initialize();

  runApp(MyApp(
    urlConfigProvider: urlConfigProvider,
    notificationService: notificationService,
    reverbService: reverbService,
  ));
}

class MyApp extends StatefulWidget {
  final UrlConfigProvider urlConfigProvider;
  final NotificationService notificationService;
  final ReverbService reverbService;

  const MyApp({
    super.key,
    required this.urlConfigProvider,
    required this.notificationService,
    required this.reverbService,
  });

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  void initState() {
    super.initState();
  }

  @override
  void dispose() {
    widget.reverbService.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        // Use the provided UrlConfigProvider (ya inicializado en main)
        ChangeNotifierProvider<UrlConfigProvider>.value(
          value: widget.urlConfigProvider,
        ),
        // Global user provider (singleton)
        ChangeNotifierProvider<UserGlobalProvider>.value(
          value: UserGlobalProvider(),
        ),
        // Provide Reverb service
        Provider<ReverbService>.value(
          value: widget.reverbService,
        ),
        // Provide notification service
        Provider<NotificationService>.value(
          value: widget.notificationService,
        ),
        // BlockchainProvider is already provided as a singleton below
        ChangeNotifierProvider(create: (context) => AuthenticatedProvider()),
        ChangeNotifierProvider(create: (context) => InmuebleProvider()),
        ChangeNotifierProvider(create: (context) => MapaProvider()),
        ChangeNotifierProvider(create: (context) => SolicitudAlquilerProvider(context: context)),
        // Use the singleton instance of BlockchainProvider
        ChangeNotifierProvider<BlockchainProvider>.value(value: BlockchainProvider.instance),
        ChangeNotifierProvider(create: (context) => ContratoProvider(context: context)),
        ChangeNotifierProvider(create: (context) => PagoProvider()),
        // Chat de Reportes IA (solo propietario)
        ChangeNotifierProvider(create: (context) => ChatReportesProvider()),
        // Dashboard Propietario
        ChangeNotifierProvider(create: (context) => DashboardPropietarioProvider()),
      ],

      child: OverlaySupport.global(
        child: MaterialApp(
        title: dotenv.env['PROJECT_NAME'] ?? 'Alquileres',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          primarySwatch: Colors.green,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF2E7D32), // Verde oscuro profesional
            primary: const Color(0xFF2E7D32),
            secondary: const Color(0xFF66BB6A), // Verde claro complementario
          ),
          useMaterial3: true,
          visualDensity: VisualDensity.adaptivePlatformDensity,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF2E7D32),
            foregroundColor: Colors.white,
          ),
          floatingActionButtonTheme: const FloatingActionButtonThemeData(
            backgroundColor: Color(0xFF2E7D32),
            foregroundColor: Colors.white,
          ),
        ),
        darkTheme: ThemeData.dark(useMaterial3: true).copyWith(
          visualDensity: VisualDensity.adaptivePlatformDensity,
          colorScheme: ColorScheme.fromSeed(
            seedColor: const Color(0xFF66BB6A), // Verde más claro para modo oscuro
            brightness: Brightness.dark,
            primary: const Color(0xFF66BB6A),
            secondary: const Color(0xFF81C784),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: Color(0xFF1B5E20),
            foregroundColor: Colors.white,
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const LoginScreen(),
          '/login': (context) => LoginScreen(),
          '/register': (context) => RegisterScreen(),
          '/home': (context) => const InmuebleScreen(),
          '/homeVisitante': (context) => const HomeVisitanteScreen(),
          '/homePropietario': (context) => HomePropietarioScreen(),
          '/homeCliente': (context) => HomeClienteScreen(),
          '/editProfile': (context) => EditProfileScreen(),
          '/notifications': (context) => NotificationCenterScreen(),
          '/mapa': (context) => const MapaInmueblesScreen(),
          '/testMap': (context) => const SimpleMapTest(),
        },
        onGenerateRoute: (settings) {
          if (settings.name == '/solicitudAlquiler') {
            final inmueble = settings.arguments as InmuebleModel;
            return MaterialPageRoute(
              builder: (context) => SolicitudAlquilerScreen(inmueble: inmueble),
            );
          }
          return null;
        },
      ),
      ),
    );
  }
}
