import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'firebase_options.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:screenshot/screenshot.dart';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';

const String adminEmail = "admin@ggempresa.com";

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(home: LoginPage());
  }
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final emailController = TextEditingController();
  final passwordController = TextEditingController();

  bool isPasswordVisible = false;

  Future<void> login() async {
    try {
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text.trim(),
      );

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (context) => const HomePage()),
      );
    } catch (e) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text("Credenciales incorrectas")));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                // 🔷 LOGO
                Image.asset('assets/logo_login.png', height: 120),

                const SizedBox(height: 20),

                const Text(
                  "Bienvenido",
                  style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
                ),

                const SizedBox(height: 10),

                const Text(
                  "Sistema de Inventario TI",
                  style: TextStyle(color: Colors.grey),
                ),

                const SizedBox(height: 30),

                // 📧 EMAIL
                TextField(
                  controller: emailController,
                  decoration: InputDecoration(
                    hintText: "Correo",
                    prefixIcon: const Icon(Icons.email),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                // PASSWORD
                TextField(
                  controller: passwordController,
                  obscureText: !isPasswordVisible,
                  decoration: InputDecoration(
                    hintText: "Contraseña",
                    prefixIcon: const Icon(Icons.lock),
                    suffixIcon: IconButton(
                      icon: Icon(
                        isPasswordVisible
                            ? Icons.visibility
                            : Icons.visibility_off,
                      ),
                      onPressed: () {
                        setState(() {
                          isPasswordVisible = !isPasswordVisible;
                        });
                      },
                    ),
                    filled: true,
                    fillColor: Colors.white,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(15),
                      borderSide: BorderSide.none,
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                // BOTÓN LOGIN
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: login,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF0F6F7C),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(15),
                      ),
                    ),
                    child: const Text(
                      "Ingresar",
                      style: TextStyle(
                        fontSize: 18, // más grande
                        fontWeight: FontWeight.bold,
                        color: Colors.white, // blanco para contraste
                        letterSpacing: 1, // opcional: se ve más elegante
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Inventario TI'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();

              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            // 🔷 LOGO
            Image.asset('assets/logo.png', height: 120),

            const SizedBox(height: 20),

            const Text(
              "Sistema de Inventario",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 30),

            // BOTONES TIPO CARD
            Expanded(
              child: GridView.count(
                crossAxisCount: 2,
                crossAxisSpacing: 16,
                mainAxisSpacing: 16,
                children: [
                  // VER ACTIVOS
                  _buildMenuCard(
                    context,
                    title: "Ver activos",
                    icon: Icons.inventory,
                    color: const Color(0xFF0F6F7C),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ActivosPage()),
                      );
                    },
                  ),

                  // REGISTRAR ACTIVO
                  _buildMenuCard(
                    context,
                    title: "Registrar activo",
                    icon: Icons.add_box,
                    color: const Color(0xFF1CA3B8),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AgregarActivoPage(),
                        ),
                      );
                    },
                  ),

                  // ESCANEAR QR
                  _buildMenuCard(
                    context,
                    title: "Escanear QR",
                    icon: Icons.qr_code_scanner,
                    color: const Color(0xFF0F6F7C),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(builder: (_) => const ScanQRPage()),
                      );
                    },
                  ),

                  // FUTURO (placeholder)
                  _buildMenuCard(
                    context,
                    title: "Reportes",
                    icon: Icons.bar_chart,
                    color: Colors.grey,
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(content: Text("Próximamente...")),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  // WIDGET REUTILIZABLE (TARJETAS)
  Widget _buildMenuCard(
    BuildContext context, {
    required String title,
    required IconData icon,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        decoration: BoxDecoration(
          color: color,
          borderRadius: BorderRadius.circular(20),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.2),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, size: 50, color: Colors.white),
            const SizedBox(height: 10),
            Text(
              title,
              style: const TextStyle(
                color: Colors.white,
                fontSize: 16,
                fontWeight: FontWeight.bold,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ActivosPage extends StatefulWidget {
  const ActivosPage({super.key});

  @override
  State<ActivosPage> createState() => _ActivosPageState();
}

class _ActivosPageState extends State<ActivosPage> {
  String searchText = "";

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = user?.email == adminEmail;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),
      appBar: AppBar(
        title: const Text('Activos TI'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.qr_code_scanner),
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(builder: (_) => const ScanQRPage()),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await FirebaseAuth.instance.signOut();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginPage()),
                (route) => false,
              );
            },
          ),
        ],
      ),

      body: Column(
        children: [
          // BUSCADOR
          Padding(
            padding: const EdgeInsets.all(12),
            child: TextField(
              decoration: InputDecoration(
                hintText: "Buscar activo...",
                prefixIcon: const Icon(Icons.search),
                filled: true,
                fillColor: Colors.white,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(15),
                  borderSide: BorderSide.none,
                ),
              ),
              onChanged: (value) {
                setState(() {
                  searchText = value.toLowerCase();
                });
              },
            ),
          ),

          // LISTA
          Expanded(
            child: StreamBuilder<QuerySnapshot>(
              stream: FirebaseFirestore.instance
                  .collection('activos')
                  .snapshots(),
              builder: (context, snapshot) {
                if (snapshot.hasError) {
                  return const Center(child: Text('Error al cargar datos'));
                }

                if (snapshot.connectionState == ConnectionState.waiting) {
                  return const Center(child: CircularProgressIndicator());
                }

                final docs = snapshot.data!.docs;

                // FILTRO
                final filteredDocs = docs.where((doc) {
                  final data = doc.data() as Map<String, dynamic>;

                  final nombre = (data['nombre'] ?? '')
                      .toString()
                      .toLowerCase();
                  final marca = (data['marca'] ?? '').toString().toLowerCase();
                  final modelo = (data['modelo'] ?? '')
                      .toString()
                      .toLowerCase();

                  return nombre.contains(searchText) ||
                      marca.contains(searchText) ||
                      modelo.contains(searchText);
                }).toList();

                if (filteredDocs.isEmpty) {
                  return const Center(child: Text('Sin resultados'));
                }

                return ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: filteredDocs.length,
                  itemBuilder: (context, index) {
                    final data =
                        filteredDocs[index].data() as Map<String, dynamic>;

                    return _buildActivoCard(
                      context,
                      data,
                      filteredDocs[index].id,
                    );
                  },
                );
              },
            ),
          ),
        ],
      ),

      floatingActionButton: isAdmin
          ? FloatingActionButton(
              backgroundColor: const Color(0xFF0F6F7C),
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => const AgregarActivoPage()),
                );
              },
              child: const Icon(Icons.add),
            )
          : null,
    );
  }

  // MISMA CARD BONITA
  Widget _buildActivoCard(
    BuildContext context,
    Map<String, dynamic> data,
    String docId,
  ) {
    final estado = data['estado'] ?? '';

    Color estadoColor;
    switch (estado) {
      case 'Activo':
        estadoColor = Colors.green;
        break;
      case 'En reparación':
        estadoColor = Colors.orange;
        break;
      case 'Baja':
        estadoColor = Colors.red;
        break;
      default:
        estadoColor = Colors.grey;
    }

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => DetalleActivoPage(data: data, docId: docId),
          ),
        );
      },
      child: Container(
        margin: const EdgeInsets.only(bottom: 12),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.08),
              blurRadius: 6,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Row(
          children: [
            Container(
              padding: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                color: const Color(0xFF0F6F7C).withOpacity(0.1),
                borderRadius: BorderRadius.circular(12),
              ),
              child: const Icon(Icons.devices, color: Color(0xFF0F6F7C)),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['nombre'] ?? 'Sin nombre',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    '${data['marca'] ?? ''} - ${data['modelo'] ?? ''}',
                    style: const TextStyle(color: Colors.grey),
                  ),
                ],
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: estadoColor.withOpacity(0.1),
                borderRadius: BorderRadius.circular(20),
              ),
              child: Text(
                estado,
                style: TextStyle(
                  color: estadoColor,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class DetalleActivoPage extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;

  const DetalleActivoPage({super.key, required this.data, required this.docId});

  @override
  State<DetalleActivoPage> createState() => _DetalleActivoPageState();
}

class _DetalleActivoPageState extends State<DetalleActivoPage> {
  final ScreenshotController screenshotController = ScreenshotController();

  Future<void> compartirQR() async {
    final image = await screenshotController.capture();

    if (image == null) return;

    final directory = await getTemporaryDirectory();
    final path = '${directory.path}/QR_${widget.docId}.png';

    final file = File(path);
    await file.writeAsBytes(image);

    await Share.shareXFiles([
      XFile(path),
    ], text: "Código QR del activo: ${widget.data['nombre']}");
  }

  Future<void> confirmarEliminacion() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text("Confirmar eliminación"),
          content: const Text(
            "¿Estás seguro de que deseas eliminar este activo?",
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text("Cancelar"),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Colors.red,
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.pop(context, true),
              child: const Text("Eliminar"),
            ),
          ],
        );
      },
    );

    // Si confirmó, eliminar
    if (confirm == true) {
      await FirebaseFirestore.instance
          .collection('activos')
          .doc(widget.docId)
          .delete();

      Navigator.pop(context);

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Activo eliminado correctamente")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;
    final isAdmin = user?.email == adminEmail;

    return Scaffold(
      backgroundColor: const Color(0xFFF5F7F9),

      appBar: AppBar(
        title: const Text('Detalle del activo'),
        centerTitle: true,
      ),

      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // NOMBRE
            Text(
              widget.data['nombre'] ?? '',
              style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 20),

            _buildSection(
              title: "Información general",
              children: [
                _infoItem("Marca", widget.data['marca']),
                _infoItem("Modelo", widget.data['modelo']),
                _infoItem("Tipo", widget.data['tipo']),
              ],
            ),

            _buildSection(
              title: "Asignación",
              children: [
                _infoItem("Usuario", widget.data['usuarioAsignado']),
                _infoItem("Departamento", widget.data['departamento']),
              ],
            ),

            _buildSection(
              title: "Estado",
              children: [_infoItem("Estado", widget.data['estado'])],
            ),

            _buildSection(
              title: "Número de serie",
              children: [_infoItem("Serie", widget.data['numeroSerie'])],
            ),

            const SizedBox(height: 20),

            // QR
            const Text(
              'Código QR',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),

            const SizedBox(height: 10),

            Center(
              child: Screenshot(
                controller: screenshotController,
                child: Container(
                  color: Colors.white,
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        widget.data['nombre'] ?? '',
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      QrImageView(
                        data: widget.docId,
                        version: QrVersions.auto,
                        size: 200,
                      ),
                    ],
                  ),
                ),
              ),
            ),

            const SizedBox(height: 20),

            Center(
              child: ElevatedButton.icon(
                onPressed: compartirQR,
                icon: const Icon(Icons.share),
                label: const Text("Compartir QR"),
                style: ElevatedButton.styleFrom(
                  backgroundColor: const Color(0xFF0F6F7C),
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    vertical: 14,
                    horizontal: 20,
                  ),
                  textStyle: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),

            const SizedBox(height: 80), // espacio para botones abajo
          ],
        ),
      ),

      // BOTONES INFERIORES
      bottomNavigationBar: isAdmin
          ? Container(
              padding: const EdgeInsets.all(12),
              color: Colors.white,
              child: Row(
                children: [
                  // EDITAR
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFF1F7A80),
                        foregroundColor: Colors.white, // TEXTO BLANCO
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(
                          fontSize: 16, // MÁS GRANDE
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => EditarActivoPage(
                              data: widget.data,
                              docId: widget.docId,
                            ),
                          ),
                        );
                      },
                      icon: const Icon(Icons.edit),
                      label: const Text("Editar"),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // 🗑 ELIMINAR
                  Expanded(
                    child: ElevatedButton.icon(
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.red,
                        foregroundColor: Colors.white, // TEXTO BLANCO
                        padding: const EdgeInsets.symmetric(vertical: 14),
                        textStyle: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onPressed: confirmarEliminacion,
                      icon: const Icon(Icons.delete),
                      label: const Text("Eliminar"),
                    ),
                  ),
                ],
              ),
            )
          : null,
    );
  }

  Widget _buildSection({
    required String title,
    required List<Widget> children,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 16),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(color: Colors.black.withOpacity(0.05), blurRadius: 6),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
          ),
          const SizedBox(height: 10),
          ...children,
        ],
      ),
    );
  }

  // ITEM
  Widget _infoItem(String label, dynamic value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 6),
      child: Text(
        "$label: ${value ?? ''}",
        style: const TextStyle(fontSize: 14),
      ),
    );
  }
}

class AgregarActivoPage extends StatefulWidget {
  const AgregarActivoPage({super.key});

  @override
  State<AgregarActivoPage> createState() => _AgregarActivoPageState();
}

class _AgregarActivoPageState extends State<AgregarActivoPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController nombreController = TextEditingController();
  final TextEditingController marcaController = TextEditingController();
  final TextEditingController modeloController = TextEditingController();
  final TextEditingController tipoController = TextEditingController();
  final TextEditingController serieController = TextEditingController();
  final TextEditingController usuarioController = TextEditingController();
  final TextEditingController departamentoController = TextEditingController();

  String estado = "Activo";

  Future<void> guardarActivo() async {
    await FirebaseFirestore.instance.collection('activos').add({
      "nombre": nombreController.text,
      "marca": marcaController.text,
      "modelo": modeloController.text,
      "tipo": tipoController.text,
      "numeroSerie": serieController.text,
      "usuarioAsignado": usuarioController.text,
      "departamento": departamentoController.text,
      "estado": estado,
      "qrCode": nombreController.text,
      "fechaRegistro": Timestamp.now(),
    });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Activo guardado correctamente")),
    );
  }

  InputDecoration estiloInput(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Agregar activo"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              // Título bonito
              const Text(
                "Registrar nuevo activo",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: nombreController,
                decoration: estiloInput('Nombre', Icons.computer),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: marcaController,
                decoration: estiloInput('Marca', Icons.business),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: modeloController,
                decoration: estiloInput('Modelo', Icons.memory),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: tipoController,
                decoration: estiloInput('Tipo', Icons.category),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: serieController,
                decoration: estiloInput('Número de serie', Icons.qr_code),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: usuarioController,
                decoration: estiloInput('Usuario', Icons.person),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: departamentoController,
                decoration: estiloInput('Departamento', Icons.apartment),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: estado,
                decoration: estiloInput('Estado', Icons.info),
                items: ["Activo", "En reparación", "Baja"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    estado = value!;
                  });
                },
              ),

              const SizedBox(height: 30),

              // BOTÓN GUARDAR
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6F7C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      guardarActivo();
                    }
                  },
                  child: const Text("Guardar activo"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class EditarActivoPage extends StatefulWidget {
  final Map<String, dynamic> data;
  final String docId;

  const EditarActivoPage({super.key, required this.data, required this.docId});

  @override
  State<EditarActivoPage> createState() => _EditarActivoPageState();
}

class _EditarActivoPageState extends State<EditarActivoPage> {
  final _formKey = GlobalKey<FormState>();

  late TextEditingController nombreController;
  late TextEditingController marcaController;
  late TextEditingController modeloController;
  late TextEditingController tipoController;
  late TextEditingController serieController;
  late TextEditingController usuarioController;
  late TextEditingController departamentoController;

  String estado = "Activo";

  @override
  void initState() {
    super.initState();

    nombreController = TextEditingController(text: widget.data['nombre']);
    marcaController = TextEditingController(text: widget.data['marca']);
    modeloController = TextEditingController(text: widget.data['modelo']);
    tipoController = TextEditingController(text: widget.data['tipo']);
    serieController = TextEditingController(text: widget.data['numeroSerie']);
    usuarioController = TextEditingController(
      text: widget.data['usuarioAsignado'],
    );
    departamentoController = TextEditingController(
      text: widget.data['departamento'],
    );

    estado = widget.data['estado'] ?? "Activo";
  }

  Future<void> actualizarActivo() async {
    await FirebaseFirestore.instance
        .collection('activos')
        .doc(widget.docId)
        .update({
          "nombre": nombreController.text,
          "marca": marcaController.text,
          "modelo": modeloController.text,
          "tipo": tipoController.text,
          "numeroSerie": serieController.text,
          "usuarioAsignado": usuarioController.text,
          "departamento": departamentoController.text,
          "estado": estado,
        });

    Navigator.pop(context);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text("Activo actualizado correctamente")),
    );
  }

  InputDecoration estiloInput(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon),
      filled: true,
      fillColor: Colors.grey[100],
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Editar activo"), centerTitle: true),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              const Text(
                "Modificar activo",
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),

              const SizedBox(height: 20),

              TextFormField(
                controller: nombreController,
                decoration: estiloInput('Nombre', Icons.computer),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: marcaController,
                decoration: estiloInput('Marca', Icons.business),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: modeloController,
                decoration: estiloInput('Modelo', Icons.memory),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: tipoController,
                decoration: estiloInput('Tipo', Icons.category),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: serieController,
                decoration: estiloInput('Número de serie', Icons.qr_code),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: usuarioController,
                decoration: estiloInput('Usuario', Icons.person),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 15),

              TextFormField(
                controller: departamentoController,
                decoration: estiloInput('Departamento', Icons.apartment),
                validator: (value) =>
                    value == null || value.isEmpty ? 'Campo obligatorio' : null,
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                initialValue: estado,
                decoration: estiloInput('Estado', Icons.info),
                items: ["Activo", "En reparación", "Baja"]
                    .map((e) => DropdownMenuItem(value: e, child: Text(e)))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    estado = value!;
                  });
                },
              ),

              const SizedBox(height: 30),

              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFF0F6F7C),
                    foregroundColor: Colors.white,
                    padding: const EdgeInsets.symmetric(vertical: 16),
                    textStyle: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  onPressed: () {
                    if (_formKey.currentState!.validate()) {
                      actualizarActivo();
                    }
                  },
                  child: const Text("Actualizar activo"),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class ScanQRPage extends StatefulWidget {
  const ScanQRPage({super.key});

  @override
  State<ScanQRPage> createState() => _ScanQRPageState();
}

class _ScanQRPageState extends State<ScanQRPage> {
  bool yaEscaneado = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Escanear QR')),
      body: MobileScanner(
        onDetect: (barcodeCapture) async {
          final List<Barcode> barcodes = barcodeCapture.barcodes;

          for (final barcode in barcodes) {
            final String? code = barcode.rawValue;

            // AQUÍ VA LA VALIDACIÓN
            if (code != null && !yaEscaneado) {
              yaEscaneado = true;

              final doc = await FirebaseFirestore.instance
                  .collection('activos')
                  .doc(code)
                  .get();

              if (doc.exists) {
                final data = doc.data() as Map<String, dynamic>;

                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) =>
                        DetalleActivoPage(data: data, docId: doc.id),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text("Activo no encontrado")),
                );
              }

              break;
            }
          }
        },
      ),
    );
  }
}
