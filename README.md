# 🌄 Dolores Hoy: 5 APIs gratuitas con buenas prácticas de seguridad (TDD)

**Actividad 5. Dolores Hoy** · Desarrollo de Aplicaciones Móviles · UTNG
Prof. Anastacio Rodríguez García · Alumno: Cristopher Gerardo Villanueva Ramírez

El tablero de la plaza de Dolores Hidalgo en tu celular: clima, tipo de cambio, próximos festivos, un resumen de Wikipedia y la foto astronómica del día de la NASA. Cinco fuentes distintas que pasan por **una sola puerta segura** (`ClienteSeguro`) y que se probaron con `MockClient`, sin internet y sin gastar cupo. Todo con el ciclo **🔴 Rojo → 🟢 Verde → 🔵 Refactor**.

| # | API | Clave | Qué muestra |
|---|---|---|---|
| 1 | Open-Meteo | No | Clima actual de Dolores Hidalgo |
| 2 | Frankfurter | No | Pesos por dólar y por euro |
| 3 | Nager.Date | No | Próximos días festivos de México |
| 4 | Wikipedia (es) | No | Resumen del tema que escribe el usuario |
| 5 | NASA APOD | **Sí** | Foto astronómica del día |

## Seguridad aplicada

| Defensa | Dónde |
|---|---|
| HTTPS obligatorio (se rechaza `http://` antes de enviar) | `ClienteSeguro.obtenerJson` |
| *Timeout* de 8 s y límite de 1 MB por respuesta | `ClienteSeguro` |
| JSON validado (HTML de un Wi-Fi con login no se trata como datos) | `ClienteSeguro` + `convertir()` |
| Claves fuera del código y del repositorio (`--dart-define`, `.gitignore`) | `ConfigClaves`, `secrets.json.example` |
| La clave nunca se imprime completa (`ab***56`) ni va a los logs (`api_key=***`) | `ConfigClaves.toString`, `redactar()` |
| Entrada del usuario validada y codificada (sin *path injection*) | `ServicioWikipedia.normalizarTema` + `pathSegments` |
| Salida del servidor validada (`soloHttps`, `media_type`) | `modelos.dart` |
| Errores inesperados con mensaje genérico | `mensajeSeguro()` |
| Una API caída no tumba a las demás (peticiones en paralelo con `Future.wait`) | `TableroViewModel` |

## Cómo ejecutar

```bash
cp secrets.json.example secrets.json      # pon tu clave de api.nasa.gov (secrets.json NO se sube)
flutter pub get
flutter test -r expanded                  # todas las pruebas, sin internet
flutter run --dart-define-from-file=secrets.json
```

## Estructura

```
lib/
  dominio/       excepciones (ErrorDeApp + mensajeSeguro) · modelos (Clima, TipoCambio, Festivo, ResumenWiki, FotoAstronomica)
  datos/         cliente_seguro (única puerta a internet) · config_claves · servicios (una clase por API)
  presentacion/  tablero_viewmodel (Carga<T> por tarjeta) · pantalla_tablero (TarjetaCarga<T> genérica)
  main.dart      composition root
test/            ayudas · cliente_seguro_test · servicios_test · seguridad_test · tablero_viewmodel_test
integration_test/capturas_test.dart   el tablero en el emulador con capturas
```

---

## Pruebas por fase (ejecutadas en el cmd)

Cada fase se ejecutó en la terminal de Windows con `flutter test -r expanded`. En la fase **roja** la prueba se corre con el archivo de producción vacío (`// TODO: falta implementar`) y falla; en la **verde** se corre con el código implementado y pasa.

### Fase 1. El guardia de la puerta: ClienteSeguro (`test/cliente_seguro_test.dart`)

Rechazo de `http://`, acentos UTF-8, cabeceras `Accept` y `User-Agent`, 429, 500, sin red, *timeout*, respuesta demasiado grande, HTML en lugar de JSON y `redactar()` para los logs.

**🔴 Fase roja**

![Fase 1 roja](capturas/fases/fase_01_roja.png)

**🟢 Fase verde**

![Fase 1 verde](capturas/fases/fase_01_verde.png)

### Fase 2. Las 5 APIs (`test/servicios_test.dart`)

Clima (rango de coordenadas, JSON incompleto, códigos WMO), tipo de cambio (tasa invertida), festivos (fecha inyectada, error de frontera, años absurdos), Wikipedia (guiones bajos, *path injection*, validación, miniaturas https) y NASA (clave en `api_key`, sin clave no hay petición, videos, `http://`, 403).

**🔴 Fase roja**

![Fase 2 roja](capturas/fases/fase_02_roja.png)

**🟢 Fase verde**

![Fase 2 verde](capturas/fases/fase_02_verde.png)

### Fase 3. Seguridad de claves y mensajes (`test/seguridad_test.dart`)

`ConfigClaves` nunca imprime la clave completa, detecta la clave de demostración y rechaza la vacía; `mensajeSeguro` no filtra detalles internos; `soloHttps` acepta solo https.

**🔴 Fase roja**

![Fase 3 roja](capturas/fases/fase_03_roja.png)

**🟢 Fase verde**

![Fase 3 verde](capturas/fases/fase_03_verde.png)

### Fase 4. El tablero resiliente (`test/tablero_viewmodel_test.dart`)

Las 5 tarjetas cargan; si una API falla las otras cuatro siguen; sin internet todas muestran un mensaje amable; se anuncia `cargando` antes de terminar; y el reto del tema de 100 letras.

**🔴 Fase roja**

![Fase 4 roja](capturas/fases/fase_04_roja.png)

**🟢 Fase verde**

![Fase 4 verde](capturas/fases/fase_04_verde.png)

### Fase 5. Todas las pruebas juntas

![Todas las pruebas](capturas/fases/fase_05_verde.png)

---

## App corriendo en el emulador

La prueba de integración usa un servidor falso con el formato documentado de cada API (capturas repetibles y sin gastar el cupo de la NASA); la captura de la ventana del emulador es la app real consultando las APIs por internet.

<!-- APP_INICIO -->
Capturas tomadas en el emulador de Android con `flutter drive` (prueba de integraci&oacute;n `integration_test/capturas_test.dart`, que recorre la app y toma una foto de cada pantalla).

**La app abierta en el emulador**

<img src="capturas/app/00_emulador.png" width="380">

| | | |
|:-:|:-:|:-:|
| <img src="capturas/app/01_tablero_5_apis.png" width="230"><br>Tablero 5 apis | <img src="capturas/app/02_wikipedia_y_nasa.png" width="230"><br>Wikipedia y nasa | <img src="capturas/app/03_tema_invalido.png" width="230"><br>Tema invalido |
| <img src="capturas/app/04_nasa_caida_las_demas_bien.png" width="230"><br>Nasa caida las demas bien | <img src="capturas/app/05_sin_internet.png" width="230"><br>Sin internet |   |

**La prueba de integraci&oacute;n ejecutada desde el cmd**

![Prueba de integraci&oacute;n en el cmd](capturas/app/prueba_integracion_cmd.png)

<!-- APP_FIN -->

---

## Checklist de seguridad

- [x] Ninguna clave está en el código ni en el repositorio (`secrets.json` ignorado)
- [x] Todas las peticiones usan https y el cliente rechaza http
- [x] Toda petición tiene *timeout* y límite de tamaño
- [x] Las direcciones se construyen con `Uri.https` / `pathSegments`, no con texto pegado
- [x] Toda entrada del usuario se valida (vacío, longitud, caracteres de control)
- [x] Toda salida del servidor se valida (tipos, `media_type`, URLs https)
- [x] Los logs usan `redactar()`; `ConfigClaves` no imprime la clave completa
- [x] Los errores inesperados muestran un mensaje genérico
- [x] Una API caída no afecta a las demás
