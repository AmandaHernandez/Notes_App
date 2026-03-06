import 'package:flutter/material.dart';
import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MisNotasApp());
}

// --- 1. MODELO DE DATOS ---
class Nota {
  String titulo;
  String contenido;

  Nota({required this.titulo, required this.contenido});

  Map<String, dynamic> toJson() => {
        'titulo': titulo,
        'contenido': contenido,
      };

  factory Nota.fromJson(Map<String, dynamic> json) => Nota(
        titulo: json['titulo'],
        contenido: json['contenido'],
      );
}

// --- 2. APLICACIÓN PRINCIPAL ---
class MisNotasApp extends StatelessWidget {
  const MisNotasApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'App de Notas',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.purple),
        useMaterial3: true,
      ),
      home: const PantallaInicio(),
    );
  }
}

// --- 3. PANTALLA PRINCIPAL (LISTA Y FONDO) ---
class PantallaInicio extends StatefulWidget {
  const PantallaInicio({super.key});

  @override
  State<PantallaInicio> createState() => _PantallaInicioState();
}

class _PantallaInicioState extends State<PantallaInicio> {
  List<Nota> notas = [];

  @override
  void initState() {
    super.initState();
    _cargarNotas(); // Carga las notas al iniciar
  }

  Future<void> _cargarNotas() async {
    final prefs = await SharedPreferences.getInstance();
    final String? notasString = prefs.getString('mis_notas');

    if (notasString != null) {
      final List<dynamic> jsonDecodificado = json.decode(notasString);
      setState(() {
        notas = jsonDecodificado.map((item) => Nota.fromJson(item)).toList();
      });
    }
  }

  Future<void> _guardarNotas() async {
    final prefs = await SharedPreferences.getInstance();
    final String notasString = json.encode(notas.map((n) => n.toJson()).toList());
    await prefs.setString('mis_notas', notasString);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Mis Notas', style: TextStyle(fontWeight: FontWeight.bold)),
        backgroundColor: Colors.purple[100], // Un tono morado suave para la barra
      ),
      
      // Contenedor principal con la imagen de fondo
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/Theme.jpeg'),
            repeat: ImageRepeat.repeat, // <-- CÓDIGO CORREGIDO PARA REPETIR EL PATRÓN
          ),
        ),
        child: notas.isEmpty
            ? const Center(
                child: Card(
                  color: Colors.white,
                  child: Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text('Aún no tienes notas. ¡Agrega una!', style: TextStyle(fontSize: 18)),
                  ),
                ),
              )
            : ListView.builder(
                itemCount: notas.length,
                itemBuilder: (context, index) {
                  return Card(
                    // Fondo blanco ligeramente transparente para que se lea bien sobre las cerezas
                    color: Colors.white.withOpacity(0.92),
                    elevation: 3,
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      title: Text(
                        notas[index].titulo,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(notas[index].contenido),
                      
                      // Botones de Editar y Eliminar
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          // Botón Editar (Morado)
                          IconButton(
                            icon: const Icon(Icons.edit, color: Colors.purple),
                            onPressed: () async {
                              final notaEditada = await Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (context) => PantallaFormularioNota(notaExistente: notas[index]),
                                ),
                              );
                              if (notaEditada != null) {
                                setState(() {
                                  notas[index] = notaEditada;
                                  _guardarNotas();
                                });
                              }
                            },
                          ),
                          // Botón Eliminar (Rojo)
                          IconButton(
                            icon: const Icon(Icons.delete, color: Colors.redAccent),
                            onPressed: () {
                              setState(() {
                                notas.removeAt(index);
                                _guardarNotas();
                              });
                            },
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
      ),

      // Botón Flotante Morado
      floatingActionButton: FloatingActionButton(
        backgroundColor: Colors.purple, // Color de fondo morado
        foregroundColor: Colors.white,  // Icono de color blanco
        onPressed: () async {
          final nuevaNota = await Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => const PantallaFormularioNota()),
          );

          if (nuevaNota != null) {
            setState(() {
              notas.add(nuevaNota);
              _guardarNotas();
            });
          }
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}

// --- 4. PANTALLA PARA AGREGAR / EDITAR NOTA ---
class PantallaFormularioNota extends StatefulWidget {
  final Nota? notaExistente;

  const PantallaFormularioNota({super.key, this.notaExistente});

  @override
  State<PantallaFormularioNota> createState() => _PantallaFormularioNotaState();
}

class _PantallaFormularioNotaState extends State<PantallaFormularioNota> {
  final _controladorTitulo = TextEditingController();
  final _controladorContenido = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.notaExistente != null) {
      _controladorTitulo.text = widget.notaExistente!.titulo;
      _controladorContenido.text = widget.notaExistente!.contenido;
    }
  }

  @override
  void dispose() {
    _controladorTitulo.dispose();
    _controladorContenido.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final esEdicion = widget.notaExistente != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(esEdicion ? 'Editar Nota' : 'Nueva Nota'),
        backgroundColor: Colors.purple[100],
      ),
      // También le ponemos el fondo de cerezas a esta pantalla para mantener el estilo
      body: Container(
        decoration: const BoxDecoration(
          image: DecorationImage(
            image: AssetImage('assets/Theme.jpeg'),
            repeat: ImageRepeat.repeat, // <-- CÓDIGO CORREGIDO PARA REPETIR EL PATRÓN
          ),
        ),
        child: Center(
          child: SingleChildScrollView(
            child: Card(
              color: Colors.white.withOpacity(0.95),
              margin: const EdgeInsets.all(16.0),
              child: Padding(
                padding: const EdgeInsets.all(16.0),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    TextField(
                      controller: _controladorTitulo,
                      decoration: const InputDecoration(
                        labelText: 'Título',
                        border: OutlineInputBorder(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _controladorContenido,
                      decoration: const InputDecoration(
                        labelText: 'Escribe tu nota aquí...',
                        border: OutlineInputBorder(),
                      ),
                      maxLines: 6,
                    ),
                    const SizedBox(height: 24),
                    SizedBox(
                      width: double.infinity,
                      height: 50,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.purple,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () {
                          if (_controladorTitulo.text.isNotEmpty || _controladorContenido.text.isNotEmpty) {
                            Nota nota = Nota(
                              titulo: _controladorTitulo.text,
                              contenido: _controladorContenido.text,
                            );
                            Navigator.pop(context, nota);
                          } else {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(content: Text('No puedes guardar una nota vacía')),
                            );
                          }
                        },
                        child: Text(esEdicion ? 'Actualizar Nota' : 'Guardar Nota', style: const TextStyle(fontSize: 16)),
                      ),
                    )
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}