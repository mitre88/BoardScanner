# BoardScanner 📱✨

<div align="center">

![BoardScanner Logo](https://img.shields.io/badge/BoardScanner-v1.0-FF6B9D?style=for-the-badge)
![iOS](https://img.shields.io/badge/iOS-18.0+-6C5B7B?style=for-the-badge&logo=apple)
![Swift](https://img.shields.io/badge/Swift-5.9-C06C84?style=for-the-badge&logo=swift)

**Captura Inteligente de Pizarrones con Apple Intelligence**

[Características](#características) • [Instalación](#instalación) • [Uso](#uso) • [Tecnologías](#tecnologías)

</div>

---

## 🌟 Descripción

**BoardScanner** es una aplicación iOS innovadora que utiliza **Apple Intelligence** y el **Vision Framework** para transformar fotos de pizarrones en apuntes organizados y mapas conceptuales automáticos.

### ¿Qué hace BoardScanner?

1. **Escanea** pizarrones físicos usando la cámara
2. **Limpia** la imagen (sin sombras, sin reflejos, corrección de perspectiva)
3. **Extrae** contenido inteligente (texto, dibujos, flechas, diagramas)
4. **Genera** automáticamente:
   - ✨ Versión de apuntes ordenados
   - 🧠 Esquemas y mapas conceptuales
   - 💡 Lista de "ideas clave"
   - ✅ "Pendientes de revisar"

## ✨ Características

### 🎨 Diseño Liquid Glass (iOS Modern Design)
- Interfaz con efecto **glassmorphism** moderno
- Animaciones fluidas y naturales
- Estilo **anime** colorido y divertido
- Componentes UI con blur y transparencias

### 🤖 Apple Intelligence
- Procesamiento **on-device** con Apple Intelligence
- Vision Framework para OCR y detección de objetos
- Natural Language Processing para análisis semántico
- Core ML para procesamiento inteligente

### 📸 Procesamiento de Imágenes
- Detección automática de pizarrones
- Corrección de perspectiva
- Eliminación de sombras y reflejos
- Mejora de contraste y nitidez
- Extracción de texto multilenguaje (Español/Inglés)

### 🧠 Generación de Contenido Inteligente
- **Apuntes estructurados**: Organiza el contenido en secciones jerárquicas
- **Mapas conceptuales**: Visualiza las relaciones entre ideas
- **Ideas clave**: Extrae los puntos más importantes
- **Pendientes**: Identifica tareas y temas para revisar

### 🎭 Experiencia de Usuario
- Pantalla de bienvenida animada
- Transiciones suaves entre vistas
- Feedback visual en tiempo real
- Diseño intuitivo y accesible

## 🚀 Instalación

### Requisitos

- **Xcode 15.0+**
- **iOS 18.0+**
- **Swift 5.9+**
- Dispositivo físico con cámara (para funcionalidad completa)

### Pasos

1. **Clonar el repositorio**
   ```bash
   git clone https://github.com/mitre88/BoardScanner.git
   cd BoardScanner
   ```

2. **Abrir el proyecto**
   ```bash
   open BoardScanner.xcodeproj
   ```

3. **Configurar equipo de desarrollo**
   - Selecciona el target `BoardScanner`
   - En "Signing & Capabilities", selecciona tu equipo de desarrollo
   - Cambia el Bundle Identifier si es necesario

4. **Compilar y ejecutar**
   - Selecciona tu dispositivo iOS
   - Presiona `Cmd + R` para compilar y ejecutar

## 📱 Uso

### Escanear un Pizarrón

1. **Inicia la app** y toca "¡Empezar!" en la pantalla de bienvenida
2. **Toca "Escanear Pizarrón"** para abrir la cámara
3. **Enfoca el pizarrón** y captura la imagen
4. **Espera** mientras la IA procesa la imagen
5. **Explora los resultados**:
   - Tab "Apuntes": Contenido organizado
   - Tab "Mapa": Mapa conceptual visual
   - Tab "Ideas": Ideas clave y pendientes

### Tips para mejores resultados

- ✅ Usa buena iluminación
- ✅ Mantén el pizarrón completo en el encuadre
- ✅ Evita reflejos directos
- ✅ Mantén la cámara estable

## 🛠 Tecnologías

### Frameworks de Apple

- **SwiftUI**: Framework de UI declarativo
- **Vision**: Procesamiento de imágenes y OCR
- **VisionKit**: Captura y escaneo de documentos
- **Core Image**: Filtros y mejora de imágenes
- **Natural Language**: Análisis de lenguaje natural
- **Core ML**: Machine Learning on-device

### Arquitectura

- **MVVM** (Model-View-ViewModel)
- **Async/Await** para operaciones asíncronas
- **Combine** para reactive programming
- Separación clara de responsabilidades

### Estructura del Proyecto

```
BoardScanner/
├── BoardScannerApp.swift          # Punto de entrada
├── Views/                         # Vistas SwiftUI
│   ├── ContentView.swift
│   ├── WelcomeView.swift         # Pantalla de bienvenida
│   ├── ScanView.swift            # Vista de escaneo
│   └── ResultsView.swift         # Vista de resultados
├── Models/                        # Modelos de datos
│   └── BoardScannerModel.swift
├── ViewModels/                    # ViewModels (lógica)
│   └── ScannerViewModel.swift
├── Services/                      # Servicios
│   ├── CameraService.swift       # Gestión de cámara
│   ├── ImageProcessingService.swift  # Procesamiento de imágenes
│   └── AIService.swift           # Inteligencia artificial
└── Utilities/                     # Utilidades
    ├── GlassModifier.swift       # Efectos liquid glass
    └── AnimatedBackground.swift   # Fondos animados
```

## 🎨 Diseño

### Paleta de Colores

- **Rosa Principal**: `#FF6B9D` - Primario vibrante
- **Rosa Medio**: `#C06C84` - Secundario
- **Púrpura**: `#6C5B7B` - Acento
- **Fondos**: Gradientes pastel con animaciones

### Tipografía

- **SF Pro Rounded**: Diseño amigable y moderno
- Tamaños variables para jerarquía visual

## 🔒 Privacidad

- ✅ Todo el procesamiento es **on-device**
- ✅ No se envían datos a servidores externos
- ✅ Las imágenes se procesan localmente
- ✅ Cumple con las políticas de privacidad de Apple

## 🤝 Contribuir

¡Las contribuciones son bienvenidas! Si quieres contribuir:

1. Fork el proyecto
2. Crea una branch para tu feature (`git checkout -b feature/AmazingFeature`)
3. Commit tus cambios (`git commit -m 'Add some AmazingFeature'`)
4. Push a la branch (`git push origin feature/AmazingFeature`)
5. Abre un Pull Request

## 📄 Licencia

Este proyecto está bajo la licencia MIT. Ver el archivo `LICENSE` para más detalles.

## 👨‍💻 Autor

**BoardScanner Team**
- GitHub: [@mitre88](https://github.com/mitre88)

## 🙏 Agradecimientos

- Apple por los increíbles frameworks
- La comunidad de Swift y SwiftUI
- Todos los beta testers

---

<div align="center">

**¿Te gusta BoardScanner? ¡Dale una ⭐️!**

Made with ❤️ and Swift

</div>
