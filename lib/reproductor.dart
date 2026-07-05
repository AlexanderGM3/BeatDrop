import 'package:flutter/material.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'login.dart';

class PantallaPrincipal extends StatefulWidget {
  final bool esInvitado;

  const PantallaPrincipal({
    super.key,
    required this.esInvitado,
  });

  @override
  State<PantallaPrincipal> createState() => _PantallaPrincipalState();
}

class _PantallaPrincipalState extends State<PantallaPrincipal> {
  int indiceSeleccionado = 0;
  int indiceCancion = 0;

  final AudioPlayer player = AudioPlayer();

  bool reproduciendo = false;
  bool aleatorioActivo = false;
  bool bucleActivo = false;

  Duration duracionTotal = Duration.zero;
  Duration posicionActual = Duration.zero;

  final List<Map<String, String>> canciones = [
  {
    "titulo": "Billie Jean",
    "archivo": "audio/Billie Jean.mp3",
  },
  {
    "titulo": "La Paisana Jacinta Intro",
    "archivo": "audio/La Paisana Jacinta Intro.mp3",
  },
  {
    "titulo": "Mr Black El Serrucho",
    "archivo": "audio/mr black el serrucho.mp3",
  },
];

  String get cancionActual => canciones[indiceCancion]["titulo"]!;

  Future<void> reproducirCancion() async {
    await player.play(
      AssetSource(canciones[indiceCancion]["archivo"]!),
    );

    setState(() {
      reproduciendo = true;
    });
  }

  Future<void> pausarCancion() async {
    await player.pause();

    setState(() {
      reproduciendo = false;
    });
  }

  Future<void> cancionSiguiente() async {
    if (canciones.length <= 1) return;

    setState(() {
      indiceCancion = (indiceCancion + 1) % canciones.length;
    });

    await reproducirCancion();
  }

  Future<void> cancionAnterior() async {
    if (canciones.length <= 1) return;

    setState(() {
      indiceCancion =
          (indiceCancion - 1 + canciones.length) % canciones.length;
    });

    await reproducirCancion();
  }

  void activarAleatorio() {
    setState(() {
      aleatorioActivo = !aleatorioActivo;
      if (aleatorioActivo) bucleActivo = false;
    });
  }

  void activarBucle() {
    setState(() {
      bucleActivo = !bucleActivo;
      if (bucleActivo) aleatorioActivo = false;
    });
  }

  String formatoTiempo(Duration duration) {
    String minutos = duration.inMinutes.toString();
    String segundos =
        duration.inSeconds.remainder(60).toString().padLeft(2, '0');

    return "$minutos:$segundos";
  }

  Future<void> manejarSesion() async {
    await player.stop();

    if (!widget.esInvitado) {
      await FirebaseAuth.instance.signOut();
    }

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (_) => const LoginPage(),
      ),
      (route) => false,
    );
  }

  void buscarCancion() {
    showSearch(
      context: context,
      delegate: BusquedaCanciones(
        canciones: canciones,
        onSeleccionar: (index) async {
          setState(() {
            indiceCancion = index;
            indiceSeleccionado = 0;
          });

          await reproducirCancion();
        },
      ),
    );
  }

  @override
  void initState() {
    super.initState();

    player.onDurationChanged.listen((duration) {
      setState(() {
        duracionTotal = duration;
      });
    });

    player.onPositionChanged.listen((position) {
      setState(() {
        posicionActual = position;
      });
    });

    player.onPlayerComplete.listen((event) async {
      if (bucleActivo) {
        await reproducirCancion();
      } else {
        setState(() {
          reproduciendo = false;
          posicionActual = Duration.zero;
        });
      }
    });
  }

  @override
  void dispose() {
    player.dispose();
    super.dispose();
  }

  Widget contenidoPrincipal() {
    if (indiceSeleccionado == 0) {
      return ListView.builder(
        itemCount: canciones.length,
        itemBuilder: (context, index) {
          return Card(
            margin: const EdgeInsets.symmetric(
              horizontal: 12,
              vertical: 6,
            ),
            color: const Color(0xFF1E1E1E),
            child: ListTile(
              leading: const Icon(
                Icons.music_note,
                color: Colors.deepPurpleAccent,
              ),
              title: Text(canciones[index]["titulo"]!),
              onTap: () async {
                setState(() {
                  indiceCancion = index;
                });

                await reproducirCancion();
              },
            ),
          );
        },
      );
    }

    return const Center(
      child: Text(
        "Playlists",
        style: TextStyle(
          fontSize: 24,
          color: Colors.grey,
        ),
      ),
    );
  }

  Widget _menu(String texto, int index) {
    bool activo = indiceSeleccionado == index;

    return GestureDetector(
      onTap: () {
        setState(() {
          indiceSeleccionado = index;
        });
      },
      child: Column(
        children: [
          Text(
            texto,
            style: TextStyle(
              color: activo ? Colors.deepPurpleAccent : Colors.grey,
              fontWeight: activo ? FontWeight.bold : FontWeight.normal,
              fontSize: 17,
            ),
          ),
          const SizedBox(height: 6),
          Container(
            height: 3,
            width: 40,
            color: activo ? Colors.deepPurpleAccent : Colors.transparent,
          ),
        ],
      ),
    );
  }

  void abrirMenuOpciones() {
    showModalBottomSheet(
      context: context,
      backgroundColor: const Color(0xFF1E1E1E),
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(20),
        ),
      ),
      builder: (context) {
        return SafeArea(
          child: Wrap(
            children: [
              ListTile(
                leading: Icon(
                  widget.esInvitado ? Icons.login : Icons.logout,
                  color: widget.esInvitado
                      ? Colors.deepPurpleAccent
                      : Colors.redAccent,
                ),
                title: Text(
                  widget.esInvitado ? "Iniciar sesión" : "Cerrar sesión",
                  style: const TextStyle(color: Colors.white),
                ),
                onTap: () {
                  Navigator.pop(context);
                  manejarSesion();
                },
              ),
            ],
          ),
        );
      },
    );
  }

  Widget reproductorInferior() {
    return Container(
      padding: const EdgeInsets.fromLTRB(14, 10, 14, 14),
      decoration: BoxDecoration(
        color: Colors.deepPurple.withValues(alpha: 0.15),
        border: const Border(
          top: BorderSide(color: Colors.white24),
        ),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                formatoTiempo(posicionActual),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
              Expanded(
                child: Slider(
                  min: 0,
                  max: duracionTotal.inSeconds.toDouble() > 0
                      ? duracionTotal.inSeconds.toDouble()
                      : 1,
                  value: posicionActual.inSeconds
                      .clamp(0, duracionTotal.inSeconds)
                      .toDouble(),
                  activeColor: Colors.deepPurpleAccent,
                  inactiveColor: Colors.white24,
                  onChanged: (value) async {
                    final nuevaPosicion = Duration(seconds: value.toInt());
                    await player.seek(nuevaPosicion);

                    setState(() {
                      posicionActual = nuevaPosicion;
                    });
                  },
                ),
              ),
              Text(
                formatoTiempo(duracionTotal),
                style: const TextStyle(fontSize: 12, color: Colors.grey),
              ),
            ],
          ),
          Text(
            cancionActual,
            style: const TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 16,
            ),
          ),
          const SizedBox(height: 8),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              IconButton(
                icon: Icon(
                  Icons.shuffle,
                  color: aleatorioActivo
                      ? Colors.deepPurpleAccent
                      : Colors.grey,
                ),
                onPressed: activarAleatorio,
              ),
              IconButton(
                icon: const Icon(
                  Icons.skip_previous,
                  color: Colors.white,
                  size: 34,
                ),
                onPressed: cancionAnterior,
              ),
              IconButton(
                icon: Icon(
                  reproduciendo
                      ? Icons.pause_circle_filled
                      : Icons.play_circle_fill,
                  color: Colors.white,
                  size: 50,
                ),
                onPressed: () {
                  if (reproduciendo) {
                    pausarCancion();
                  } else {
                    reproducirCancion();
                  }
                },
              ),
              IconButton(
                icon: const Icon(
                  Icons.skip_next,
                  color: Colors.white,
                  size: 34,
                ),
                onPressed: cancionSiguiente,
              ),
              IconButton(
                icon: Icon(
                  Icons.repeat,
                  color:
                      bucleActivo ? Colors.deepPurpleAccent : Colors.grey,
                ),
                onPressed: activarBucle,
              ),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "BeatDrop",
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 28,
          ),
        ),
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: buscarCancion,
          ),
          IconButton(
            icon: const Icon(Icons.more_vert),
            onPressed: abrirMenuOpciones,
          ),
        ],
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                _menu("Canciones", 0),
                _menu("Playlists", 1),
              ],
            ),
          ),
          const SizedBox(height: 15),
          Expanded(
            child: contenidoPrincipal(),
          ),
          reproductorInferior(),
        ],
      ),
    );
  }
}

class BusquedaCanciones extends SearchDelegate {
  final List<Map<String, String>> canciones;
  final Function(int index) onSeleccionar;

  BusquedaCanciones({
    required this.canciones,
    required this.onSeleccionar,
  });

  @override
  String get searchFieldLabel => "Buscar canción";

  @override
  ThemeData appBarTheme(BuildContext context) {
    return ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: const Color(0xFF121212),
      appBarTheme: const AppBarTheme(
        backgroundColor: Color(0xFF121212),
        foregroundColor: Colors.white,
      ),
      inputDecorationTheme: const InputDecorationTheme(
        hintStyle: TextStyle(color: Colors.grey),
      ),
      textTheme: const TextTheme(
        titleLarge: TextStyle(color: Colors.white),
      ),
    );
  }

  @override
  List<Widget>? buildActions(BuildContext context) {
    return [
      IconButton(
        icon: const Icon(Icons.clear),
        onPressed: () {
          query = "";
        },
      ),
    ];
  }

  @override
  Widget? buildLeading(BuildContext context) {
    return IconButton(
      icon: const Icon(Icons.arrow_back),
      onPressed: () {
        close(context, null);
      },
    );
  }

  @override
  Widget buildResults(BuildContext context) {
    return _resultadoBusqueda(context);
  }

  @override
  Widget buildSuggestions(BuildContext context) {
    return _resultadoBusqueda(context);
  }

  Widget _resultadoBusqueda(BuildContext context) {
    final resultados = canciones.asMap().entries.where((entry) {
      final titulo = entry.value["titulo"]!.toLowerCase();
      final busqueda = query.toLowerCase();

      return titulo.contains(busqueda);
    }).toList();

    if (query.isEmpty) {
      return const Center(
        child: Text(
          "Escribe el nombre de una canción",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    if (resultados.isEmpty) {
      return const Center(
        child: Text(
          "No se encontraron canciones",
          style: TextStyle(color: Colors.grey),
        ),
      );
    }

    return ListView.builder(
      itemCount: resultados.length,
      itemBuilder: (context, index) {
        final cancion = resultados[index].value;
        final indiceOriginal = resultados[index].key;

        return ListTile(
          leading: const Icon(
            Icons.music_note,
            color: Colors.deepPurpleAccent,
          ),
          title: Text(
            cancion["titulo"]!,
            style: const TextStyle(color: Colors.white),
          ),
          onTap: () {
            close(context, null);
            onSeleccionar(indiceOriginal);
          },
        );
      },
    );
  }
}