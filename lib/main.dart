import 'package:flutter/material.dart';
import 'package:executor_lib/executor_lib.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return const MaterialApp(
      debugShowCheckedModeBanner: false,
      home: ExecutorDemo(),
    );
  }
}

class ExecutorDemo extends StatefulWidget {
  const ExecutorDemo({super.key});

  @override
  State<ExecutorDemo> createState() => _ExecutorDemoState();
}

class _ExecutorDemoState extends State<ExecutorDemo> {
  late Executor executor;
  String result = 'Presiona el botón para comenzar';
  bool isLoading = false;

  @override
  void initState() {
    super.initState();
    // Crear un executor que usa isolates
    executor = IsolateExecutor();
  }

  @override
  void dispose() {
    executor.close();
    super.dispose();
  }

  Future<void> _executeTask() async {
    setState(() {
      isLoading = true;
      result = 'Ejecutando tarea pesada...';
    });

    try {
      // Crear una tarea pesada
      final job = Job<void, String>(
        'TareaPesada',
        (input) {
          // Simular trabajo pesado - suma de números
          int sum = 0;
          for (int i = 0; i < 100000000; i++) {
            sum += i;
          }
          return 'Resultado: $sum';
        },
        null,
      );

      // Ejecutar la tarea en el executor
      final jobResult = await executor.submit(job);

      setState(() {
        result = jobResult;
        isLoading = false;
      });
    } catch (e) {
      setState(() {
        result = 'Error: $e';
        isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Executor Simple'),
        backgroundColor: Colors.blue,
        foregroundColor: Colors.white,
      ),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(20.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.rocket_launch,
                size: 80,
                color: Colors.blue,
              ),
              const SizedBox(height: 30),
              const Text(
                'Demo de Executor Real',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      const Text(
                        'Estado:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      const SizedBox(height: 10),
                      Text(
                        result,
                        textAlign: TextAlign.center,
                        style: const TextStyle(fontSize: 16),
                      ),
                      if (isLoading) ...[
                        const SizedBox(height: 20),
                        const CircularProgressIndicator(),
                      ],
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: isLoading ? null : _executeTask,
                icon: const Icon(Icons.play_arrow),
                label: const Text('Ejecutar Tarea Pesada'),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  foregroundColor: Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 30,
                    vertical: 15,
                  ),
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Esta tarea se ejecuta en un isolate separado\nsin bloquear la UI',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: Colors.grey,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
