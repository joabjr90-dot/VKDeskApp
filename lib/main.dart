import 'package:flutter/material.dart';

void main() => runApp(const VKDeskApp());

const bg = Color(0xFF10131B);
const panel = Color(0xFF1B2030);
const accent = Color(0xFF7C5CFC);

class VKDeskApp extends StatelessWidget {
  const VKDeskApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
    debugShowCheckedModeBanner: false,
    title: 'VK Desk',
    theme: ThemeData.dark().copyWith(
      scaffoldBackgroundColor: bg,
      colorScheme: ColorScheme.fromSeed(seedColor: accent, brightness: Brightness.dark),
      cardColor: panel,
      appBarTheme: const AppBarTheme(backgroundColor: bg, elevation: 0),
    ),
    home: const HomePage(),
  );
}

class HomePage extends StatefulWidget {
  const HomePage({super.key});
  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int tab = 0;
  final List<Map<String, String>> jobs = [
    {'client':'María López', 'number':'004', 'status':'Sin diseñador', 'designer':''},
    {'client':'Carlos Pérez', 'number':'005', 'status':'En diseño', 'designer':'Ana'},
    {'client':'Tienda Sol', 'number':'006', 'status':'Diseño terminado', 'designer':'Luis'},
  ];
  final List<String> activity = ['Centro de Diseño listo para recibir trabajos.'];
  final List<String> pages = ['Inicio', 'Pedidos', 'Centro de Diseño', 'Ranking', 'Más'];

  void claim(int i) {
    if (jobs[i]['status'] != 'Sin diseñador') return;
    setState(() {
      jobs[i]['status'] = 'En diseño';
      jobs[i]['designer'] = 'Tu usuario';
      activity.insert(0, 'Tu usuario está diseñando el trabajo del cliente #${jobs[i]['number']}.');
    });
    ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Trabajo asignado en esta demostración.')));
  }

  @override
  Widget build(BuildContext context) {
    final Widget page = switch (tab) {
      0 => dashboard(),
      1 => orders(),
      2 => designCenter(),
      3 => ranking(),
      _ => more(),
    };
    return Scaffold(
      appBar: AppBar(title: Row(children: [const Icon(Icons.layers_rounded, color: accent), const SizedBox(width: 10), const Text('VK Desk', style: TextStyle(fontWeight: FontWeight.bold)), const Spacer(), const Icon(Icons.cloud_off, color: Colors.orange, size: 18), const SizedBox(width: 6), const Text('Demo sin conexión', style: TextStyle(fontSize: 11, color: Colors.orange))])),
      body: SafeArea(child: page),
      bottomNavigationBar: NavigationBar(
        backgroundColor: panel, selectedIndex: tab,
        onDestinationSelected: (v) => setState(() => tab = v),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.home_outlined), selectedIcon: Icon(Icons.home), label: 'Inicio'),
          NavigationDestination(icon: Icon(Icons.receipt_long_outlined), label: 'Pedidos'),
          NavigationDestination(icon: Icon(Icons.design_services_outlined), label: 'Diseño'),
          NavigationDestination(icon: Icon(Icons.emoji_events_outlined), label: 'Ranking'),
          NavigationDestination(icon: Icon(Icons.grid_view), label: 'Más'),
        ],
      ),
    );
  }

  Widget heading(String title, String subtitle) => Padding(padding: const EdgeInsets.fromLTRB(18, 18, 18, 12), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text(title, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)), const SizedBox(height: 5), Text(subtitle, style: TextStyle(color: Colors.white.withOpacity(.6)))]));
  Widget tile(String title, String value, IconData icon) => Card(child: Padding(padding: const EdgeInsets.all(16), child: Row(children: [CircleAvatar(backgroundColor: accent.withOpacity(.18), child: Icon(icon, color: accent)), const SizedBox(width: 12), Expanded(child: Text(title)), Text(value, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold))])));

  Widget dashboard() => ListView(children: [heading('Panel principal', 'Resumen de tu negocio'), tile('Pedidos activos', '3', Icons.assignment), tile('Trabajos en diseño', '${jobs.where((j) => j['status'] == 'En diseño').length}', Icons.palette), tile('Diseños terminados', '${jobs.where((j) => j['status'] == 'Diseño terminado').length}', Icons.check_circle), heading('Actividad reciente', 'Movimientos del Centro de Diseño'), ...activity.take(5).map((a) => ListTile(leading: const Icon(Icons.notifications_none, color: accent), title: Text(a))) ]);

  Widget orders() => ListView(children: [heading('Pedidos', 'Pedidos personalizados de clientes'), ...jobs.map((j) => Card(child: ListTile(leading: const Icon(Icons.shopping_bag_outlined, color: accent), title: Text('Cliente ${j['number']} · ${j['client']}'), subtitle: Text(j['status'] ?? ''), trailing: const Icon(Icons.chevron_right))))]);

  Widget designCenter() => ListView(children: [heading('Centro de Diseño', 'Trabajos disponibles para los diseñadores'), Padding(padding: const EdgeInsets.symmetric(horizontal: 18), child: Card(color: const Color(0xFF25213D), child: const Padding(padding: EdgeInsets.all(14), child: Text('Al tomar un trabajo, el sistema debe avisar a todos los dispositivos VK Desk cuando exista conexión. Esta versión es una demostración local.')))), ...List.generate(jobs.length, (i) { final j = jobs[i]; final available = j['status'] == 'Sin diseñador'; return Card(child: Padding(padding: const EdgeInsets.all(14), child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [Text('Pedido #${j['number']}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 17)), const SizedBox(height: 4), Text('Cliente: ${j['client']}'), const SizedBox(height: 8), Row(children: [const Icon(Icons.circle, size: 9, color: accent), const SizedBox(width: 7), Text(j['status'] ?? ''), if ((j['designer'] ?? '').isNotEmpty) Text(' · ${j['designer']}')]), const SizedBox(height: 10), Align(alignment: Alignment.centerRight, child: FilledButton(onPressed: available ? () => claim(i) : null, child: Text(available ? 'Hacer diseño' : 'No disponible')))]))); }), heading('Notificaciones recientes', 'Actividad visible en esta demostración'), ...activity.map((a) => ListTile(leading: const Icon(Icons.notifications_active_outlined), title: Text(a))) ]);

  Widget ranking() => ListView(children: [heading('Ranking de Diseñadores', 'Reconocimiento por diseños terminados'), Card(child: Column(children: const [ListTile(leading: Text('🥇', style: TextStyle(fontSize: 26)), title: Text('Primer lugar'), subtitle: Text('Diseñador con más trabajos terminados'), trailing: Text('—')), Divider(height: 1), ListTile(leading: Text('🥈', style: TextStyle(fontSize: 26)), title: Text('Segundo lugar'), trailing: Text('—')), Divider(height: 1), ListTile(leading: Text('🥉', style: TextStyle(fontSize: 26)), title: Text('Tercer lugar'), trailing: Text('—'))])), heading('Resumen anual', 'Productividad por diseñador'), const Card(child: Padding(padding: EdgeInsets.all(16), child: Text('El reporte anual deberá mostrar el total de diseños terminados por persona, el desglose por mes, comparación entre años y diseñador del año. Los datos reales se habilitarán al conectar la base de datos.')))]);

  Widget more() => ListView(children: [heading('Más opciones', 'Herramientas de VK Desk'), const Card(child: Column(children: [ListTile(leading: Icon(Icons.people_outline), title: Text('Empleados y permisos')), Divider(height: 1), ListTile(leading: Icon(Icons.payments_outlined), title: Text('Ventas y abonos')), Divider(height: 1), ListTile(leading: Icon(Icons.bar_chart), title: Text('Reportes')), Divider(height: 1), ListTile(leading: Icon(Icons.sync), title: Text('Sincronización'))])), const Padding(padding: EdgeInsets.all(18), child: Text('Nota: esta entrega es un prototipo visual. Aún no guarda información permanentemente ni envía notificaciones reales entre teléfonos.'))]);
}
