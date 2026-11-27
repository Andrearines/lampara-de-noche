# 🌙 Lámpara de Noche (Night Lamp) - Flutter

Una aplicación multiplataforma moderna, relajante y personalizable para **Linux**, **Android** e **iOS** diseñada para transformar tu dispositivo en la lámpara de noche perfecta para descansar, leer o ambientar tu habitación.

---

## ✨ Características Principales

### 1. 🎚️ Control Total de Brillo e Intensidad
- **Brillo (0% a 100%)**: Regulación fina para iluminación tenue de dormitorio o luz ambiental clara.
- **Intensidad de Difusión**: Ajusta el radio de expansión de la luz y el halo ambiental.
- **Modo Pantalla Completa**: Aprovecha toda la pantalla de tu teléfono, tablet o monitor como foco de luz.

### 2. 🌡️ Temperatura de Color Realista (Kelvin: 1000K a 7500K)
- Algoritmo físico de radiación Planckiana (Tanner Helland) para tonos de luz naturales:
  - **1000K - 1800K**: *Fuego Íntimo y Luz de Vela* (Ámbar profundo, 0% luz azul para maximizar melatonina).
  - **2200K - 2700K**: *Incandescente Cálido* (Luz suave de cabecera de cama).
  - **3500K - 4500K**: *Blanco Cálido / Luz de Luna* (Ideal para lectura nocturna).
  - **6000K - 7500K**: *Luz Natural / Amanecer*.

### 3. 🎨 Selector de Color Completo y Escenas Predefinidas
- **Selector HSL continuo**: Selección libre de cualquier matiz y saturación.
- **Escenas instantáneas con un toque**:
  - 🕯️ *Vela Ámbar*
  - 🌅 *Atardecer Melatonina*
  - 💡 *Cálido Dormitorio*
  - 🌙 *Luz de Luna*
  - 💜 *Lavanda Relajante*
  - 🌲 *Bosque Místico*
  - 🌌 *Aurora Boreal*
  - 🌋 *Lava Retro*
  - 🌸 *Rosa Dulce*

### 4. ✨ Modos Dinámicos y Efectos de Iluminación
- **Luz Fija (Solid Glow)**: Luz continua y serena.
- **Vela Titilante (Candle Flicker)**: Simulación orgánica de la llama de una vela con parpadeo suave y natural.
- **Respiración Zen (Breathing Light)**: Pulso rítmico que guía tu respiración (técnica de relajación 4-7-8) para conciliar el sueño.
- **Ciclo Aurora (Aurora Sweep)**: Transición hipnótica y gradual por tonos relajantes.
- **Cielo Estrellado (Starlight)**: Destellos de micro-estrellas sobre el manto de color nocturno.
- **Lámpara de Lava (Lava Lamp)**: Esferas fluidas orgánicas que ascienden y flotan suavemente.

### 5. 🪔 Diseños Visuales de Lámpara
- **Pantalla Completa**: Difusión ambiental envolvente.
- **Esfera Radiante (Modern 3D Orb)**: Lámpara minimalista moderna con halo y pedestal.
- **Lámpara Nórdica**: Estilo cilíndrico escandinavo con base de madera.

### 6. ⏱️ Temporizador de Apagado (Sleep Timer) con Fade Out
- Programa el apagado automático (15m, 30m, 45m, 60m, 90m, 120m).
- **Desvanecimiento progresivo**: Durante los últimos 3 minutos, la luz se atenúa gradualmente hasta apagarse sola sin interrumpir tu sueño.

### 7. ⏰ Reloj Digital Minimalista & Modo Mesa de Noche
- Reloj digital de bajo brillo en la parte superior.
- Toque simple para ocultar todos los controles y dejar solo la luz y el reloj.
- **Bloqueo de pantalla (Lock Mode)**: Evita toques involuntarios mientras duermes.

### 8. 📱 Mantener Pantalla Encendida (Wakelock)
- Impide que el dispositivo bloquee la pantalla mientras la lámpara esté en uso (compatible con Linux, Android e iOS mediante `wakelock_plus`).

---

## 👆 Controles Gestuales Directos

| Gesto | Acción |
|---|---|
| **Deslizar Arriba / Abajo** | Subir o bajar el brillo al instante |
| **Deslizar Izquierda / Derecha** | Cambiar temperatura de color (Kelvin) o tono |
| **Doble Toque** | Encender / Apagar la lámpara |
| **Toque Simple** | Mostrar / Ocultar panel de controles flotante |
| **Mantener Presionado** | Bloquear / Desbloquear pantalla (Modo noche) |

---

## 🚀 Cómo Ejecutar en Cada Plataforma

### 🐧 Linux Desktop
```bash
# Ejecutar en modo desarrollo
flutter run -d linux

# O ejecutar el binario compilado directamente:
./build/linux/x64/debug/bundle/lampara_de_noche
```

### 📱 Android
Conecta tu dispositivo Android con depuración USB habilitada o por Wi-Fi ADB:
```bash
flutter run -d android
```

### 🍏 iOS (macOS requerido para compilar)
```bash
flutter run -d ios
```

---

## 📁 Arquitectura del Código

- [`lib/main.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/main.dart): Orquestador principal, gestos táctiles, wakelock, temporizador y estado de la lámpara.
- [`lib/models/lamp_modes.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/models/lamp_modes.dart): Modelos de datos para estilos de lámpara, efectos dinámicos, modos de color y presets.
- [`lib/utils/color_temperature.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/utils/color_temperature.dart): Algoritmo físico de conversión Kelvin a RGB (1000K - 10000K).
- [`lib/widgets/lamp_canvas.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/lamp_canvas.dart): Motor de renderizado visual del haz de luz, lámpara 3D y fondos dinámicos.
- [`lib/widgets/candle_painter.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/candle_painter.dart): Pintor vectorial animado con parpadeo estocástico de flama.
- [`lib/widgets/lava_painter.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/lava_painter.dart): Pintor de lámpara de lava con fluido de metabolas suspendidas.
- [`lib/widgets/starlight_painter.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/starlight_painter.dart): Pintor de estrellas parpadeantes.
- [`lib/widgets/digital_clock.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/digital_clock.dart): Reloj digital de mesa de noche con luminiscencia ambiental.
- [`lib/widgets/color_wheel_picker.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/color_wheel_picker.dart): Control de temperatura Kelvin y paleta HSL con presets.
- [`lib/widgets/lamp_controls_sheet.dart`](file:///home/steven/Desktop/codigo/proyectos/lampara%20de%20noche/lib/widgets/lamp_controls_sheet.dart): Panel flotante con diseño *Glassmorphism* y pestañas de ajuste.
