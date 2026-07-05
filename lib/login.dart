import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'registro.dart';
import 'reproductor.dart';

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});

  @override
  State<LoginPage> createState() => _LoginPageState();
}

class _LoginPageState extends State<LoginPage> {
  final usuarioCorreoController = TextEditingController();
  final passwordController = TextEditingController();

  bool cargando = false;

  Future<String?> obtenerCorreoDesdeUsuario(String usuario) async {
    final resultado = await FirebaseFirestore.instance
        .collection('usuarios')
        .where('usuario', isEqualTo: usuario)
        .limit(1)
        .get();

    if (resultado.docs.isEmpty) {
      return null;
    }

    return resultado.docs.first['correo'];
  }

  Future<void> iniciarSesion() async {
    String usuarioOCorreo = usuarioCorreoController.text.trim();
    String password = passwordController.text.trim();

    if (usuarioOCorreo.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Complete todos los campos")),
      );
      return;
    }

    setState(() {
      cargando = true;
    });

    try {
      String correoFinal = usuarioOCorreo;

      if (!usuarioOCorreo.contains('@')) {
        String? correoEncontrado =
            await obtenerCorreoDesdeUsuario(usuarioOCorreo);

        if (correoEncontrado == null) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text("Usuario no encontrado")),
          );

          setState(() {
            cargando = false;
          });

          return;
        }

        correoFinal = correoEncontrado;
      }

      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: correoFinal,
        password: password,
      );

      if (!mounted) return;

      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => const PantallaPrincipal(esInvitado: false),
        ),
      );
    } on FirebaseAuthException catch (e) {
      String mensaje = "Error al iniciar sesión";

      if (e.code == 'user-not-found') {
        mensaje = "No existe una cuenta con ese correo";
      } else if (e.code == 'wrong-password') {
        mensaje = "Contraseña incorrecta";
      } else if (e.code == 'invalid-email') {
        mensaje = "Correo inválido";
      } else if (e.code == 'invalid-credential') {
        mensaje = "Usuario, correo o contraseña incorrectos";
      }

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje)),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          cargando = false;
        });
      }
    }
  }

  void entrarComoInvitado() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (_) => const PantallaPrincipal(esInvitado: true),
      ),
    );
  }

  @override
  void dispose() {
    usuarioCorreoController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(25),
            child: Column(
              children: [
                const Icon(
                  Icons.music_note,
                  size: 100,
                  color: Colors.deepPurple,
                ),
                const SizedBox(height: 20),
                const Text(
                  "BeatDrop",
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 40),
                TextField(
                  controller: usuarioCorreoController,
                  decoration: const InputDecoration(
                    labelText: "Usuario o correo",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 15),
                TextField(
                  controller: passwordController,
                  obscureText: true,
                  decoration: const InputDecoration(
                    labelText: "Contraseña",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 25),
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: cargando ? null : iniciarSesion,
                    child: cargando
                        ? const CircularProgressIndicator()
                        : const Text("Iniciar Sesión"),
                  ),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => const RegistroPage(),
                      ),
                    );
                  },
                  child: const Text("¿No tienes cuenta? Regístrate"),
                ),
                const SizedBox(height: 10),
                TextButton(
                  onPressed: entrarComoInvitado,
                  child: const Text("Entrar como invitado"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}