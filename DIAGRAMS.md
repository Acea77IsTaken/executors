# Diagramas de Arquitectura - Executors, Dart y Flutter

## 🏗️ Arquitectura General de Dart

```
┌─────────────────────────────────────────────────────────────┐
│                    DART RUNTIME                             │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────────────────────┐ │
│  │   Main Isolate  │    │      Worker Isolates           │ │
│  │                 │    │  ┌─────────┐ ┌─────────┐       │ │
│  │  ┌─────────────┐│    │  │Executor │ │Executor │  ...  │ │
│  │  │ Event Loop  ││    │  │Worker 1 │ │Worker 2 │       │ │
│  │  │             ││    │  └─────────┘ └─────────┘       │ │
│  │  │ Microtasks  ││    │                                │ │
│  │  │ Event Queue ││    │                                │ │
│  │  └─────────────┘│    │                                │ │
│  │                 │    │                                │ │
│  │  ┌─────────────┐│    │                                │ │
│  │  │   Flutter   ││    │                                │ │
│  │  │   Engine    ││    │                                │ │
│  │  └─────────────┘│    │                                │ │
│  └─────────────────┘    └─────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## 🔄 Flujo de Executors

```
┌─────────────────┐
│   Usuario       │
│   Presiona      │
│   Botón         │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│ Crear Executor  │
│                 │
│ executor =      │
│ Executor()      │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│ Ejecutar Tareas │
│                 │
│ for (i=1; i<=5) │
│   executor.run()│
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│ Future.wait()   │
│                 │
│ Espera todas    │
│ las tareas      │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│ Actualizar UI   │
│                 │
│ setState()      │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│ Cerrar Executor │
│                 │
│ executor.close()│
└─────────────────┘
```

## 🧵 Comparación de Métodos

### Executor (Recomendado)
```
Main Thread          Executor Pool
┌─────────────┐      ┌─────────────┐
│ UI Responsive│      │ Task 1      │
│             │      │ Task 2      │
│             │      │ Task 3      │
│             │      │ Task 4      │
│             │      │ Task 5      │
└─────────────┘      └─────────────┘
        │                     │
        └───── Results ───────┘
```

### Isolate (Tradicional)
```
Main Thread          Isolate
┌─────────────┐      ┌─────────────┐
│ UI Responsive│      │             │
│             │      │ Heavy Work  │
│             │      │             │
│             │      │             │
│             │      │             │
└─────────────┘      └─────────────┘
        │                     │
        └── SendPort/ReceivePort ──┘
```

### Main Thread (Bloqueante)
```
Main Thread
┌─────────────────────────────┐
│ UI BLOQUEADA                │
│                             │
│ Heavy Work                  │
│ (No responsive)             │
│                             │
│                             │
└─────────────────────────────┘
```

## 🎯 Event Loop de Dart

```
┌─────────────────────────────────────┐
│           EVENT LOOP                │
├─────────────────────────────────────┤
│  ┌─────────────────────────────────┐ │
│  │        MICROTASKS               │ │ ← Alta prioridad
│  │  - Future.microtask()           │ │
│  │  - scheduleMicrotask()          │ │
│  └─────────────────────────────────┘ │
│  ┌─────────────────────────────────┐ │
│  │        EVENT QUEUE              │ │ ← Baja prioridad
│  │  - Timer                        │ │
│  │  - I/O operations               │ │
│  │  - User interactions            │ │
│  │  - HTTP requests                │ │
│  └─────────────────────────────────┘ │
└─────────────────────────────────────┘
```

## 🏛️ Arquitectura de Flutter

```
┌─────────────────────────────────────────────────────────────┐
│                    FLUTTER FRAMEWORK                        │
├─────────────────────────────────────────────────────────────┤
│  ┌─────────────────┐    ┌─────────────────────────────────┐ │
│  │   Dart Layer    │    │      Native Layer              │ │
│  │                 │    │                                │ │
│  │  ┌─────────────┐│    │  ┌─────────┐ ┌─────────┐       │ │
│  │  │   Widgets   ││    │  │ Android │ │   iOS   │       │ │
│  │  │             ││    │  │ Engine  │ │ Engine  │       │ │
│  │  │  ┌─────────┐││    │  └─────────┘ └─────────┘       │ │
│  │  │  │Elements │││    │                                │ │
│  │  │  └─────────┘││    │                                │ │
│  │  │             ││    │                                │ │
│  │  │  ┌─────────┐││    │                                │ │
│  │  │  │ Render  │││    │                                │ │
│  │  │  │ Objects │││    │                                │ │
│  │  │  └─────────┘││    │                                │ │
│  │  └─────────────┘│    │                                │ │
│  └─────────────────┘    └─────────────────────────────────┘ │
└─────────────────────────────────────────────────────────────┘
```

## 🔄 Ciclo de Vida de un Widget

```
┌─────────────────┐
│   createState() │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│   initState()   │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│     build()     │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│   setState()    │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│     build()     │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│    dispose()    │
└─────────────────┘
```

## 📊 Comparación de Rendimiento

### Tiempo de Ejecución
```
Tiempo (ms)
    │
1000├───────────────────────────────────────── Main Thread
    │
 800├
    │
 600├
    │
 400├
    │
 200├
    │
 100├───────────── Executor/Isolate
    │
   0└─────────────────────────────────────────
    1    2    3    4    5    6    7    8    9   10
                    Número de Tareas
```

### Uso de Memoria
```
Memoria (MB)
    │
  50├
    │
  40├
    │
  30├
    │
  20├
    │
  10├
    │
   0└─────────────────────────────────────────
    0    1    2    3    4    5    6    7    8    9   10
                    Tiempo (segundos)

Executor: ──── (Gestión automática)
Isolate:  ···· (Gestión manual)
Main:     ████ (Sin overhead)
```

## 🎯 Casos de Uso por Escenario

### Procesamiento de Imágenes
```
┌─────────────────┐
│   Imagen        │
│   Original      │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│   Executor      │
│                 │
│  ┌─────────────┐│
│  │ Redimension ││
│  └─────────────┘│
│  ┌─────────────┐│
│  │ Aplicar     ││
│  │ Filtros     ││
│  └─────────────┘│
│  ┌─────────────┐│
│  │ Comprimir   ││
│  └─────────────┘│
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│   Imagen        │
│   Procesada     │
└─────────────────┘
```

### Cálculos Matemáticos
```
┌─────────────────┐
│   Datos         │
│   de Entrada    │
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│   Executor      │
│                 │
│  ┌─────────────┐│
│  │ Algoritmo 1 ││
│  └─────────────┘│
│  ┌─────────────┐│
│  │ Algoritmo 2 ││
│  └─────────────┘│
│  ┌─────────────┐│
│  │ Algoritmo 3 ││
│  └─────────────┘│
└─────────┬───────┘
          │
          ▼
┌─────────────────┐
│   Resultados    │
│   Combinados    │
└─────────────────┘
```

## 🚀 Flujo de Comunicación

### Executor Communication
```
Main Thread          Executor
┌─────────────┐      ┌─────────────┐
│             │      │             │
│   Request   │─────▶│   Process   │
│             │      │             │
│             │◀─────│   Response  │
│             │      │             │
└─────────────┘      └─────────────┘
```

### Isolate Communication
```
Main Thread          Isolate
┌─────────────┐      ┌─────────────┐
│             │      │             │
│ SendPort    │─────▶│ ReceivePort │
│             │      │             │
│ ReceivePort │◀─────│ SendPort    │
│             │      │             │
└─────────────┘      └─────────────┘
```

---

*Estos diagramas ilustran los conceptos fundamentales de concurrencia en Dart y Flutter, mostrando cómo los executors simplifican el procesamiento concurrente mientras mantienen la UI responsiva.*
