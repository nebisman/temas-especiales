# Guía de instalación de herramientas para control supervisorio

## Instalación de OpenPLC Runtime v3 en Windows

El instalador [`instalar_openplc_v3.ps1`](instalar_openplc_v3.ps1) instala OpenPLC Runtime v3 dentro
de una distribución propia de WSL2 (`OpenPLC-v3`) y deja en el Escritorio los accesos directos
**Iniciar OpenPLC v3** y **Detener OpenPLC v3**. No modifica una instalación de OpenPLC Runtime v4.

**Requisitos:** Windows 10 u 11 de 64 bits (Intel o AMD), virtualización activada, permisos de
administrador, unos 6 GB libres en `C:` e internet.

1. Abra **PowerShell** (no el *Símbolo del sistema*), pegue este comando, que es una sola línea, y
   pulse Enter:

   ```powershell
   $f='C:\OpenPLCv3\instalar_openplc_v3.ps1'; New-Item -ItemType Directory -Force C:\OpenPLCv3 | Out-Null; [Net.ServicePointManager]::SecurityProtocol='Tls12'; Invoke-WebRequest -UseBasicParsing 'https://raw.githubusercontent.com/nebisman/temas-especiales/main/practica_control_supervisorio/instalacion/instalar_openplc_v3.ps1' -OutFile $f; powershell -NoProfile -ExecutionPolicy Bypass -File $f
   ```

2. Acepte la ventana de permisos. La instalación sigue en una ventana nueva y tarda entre 15 y 30
   minutos; no la cierre hasta que diga **OpenPLC Runtime v3 instalado**. Si pide reiniciar,
   responda `s`: la instalación continúa sola al iniciar sesión. Si no continúa, ejecute de nuevo el
   comando.
3. En <http://localhost:8080>, entre con usuario `openplc` y clave `openplc`.

   <img src="imagenes/openplc_v3_login.png" alt="Página de inicio de sesión de OpenPLC v3 en http://localhost:8080" width="500">

Para usarlo, abra **Iniciar OpenPLC v3** y deje abierta su ventana mientras trabaja. Para apagarlo,
use **Detener OpenPLC v3**.

Para conectarlo con Factory I/O u Open Industry, en *Slave Devices* no use `127.0.0.1`: OpenPLC v3
corre dentro de WSL y allí esa dirección no es Windows. Vea
[cómo conectarlo](openplc_v3_solucion_problemas.md#conectar-con-factory-io-u-open-industry).

Si algo falla, vea la [solución de problemas](openplc_v3_solucion_problemas.md#solución-de-problemas).

## Instalación de Factory I/O

[Factory I/O](https://factoryio.com/),  es el simulador 3D de las prácticas. Las escenas
del curso están en [`factory_io/Factory scenes`](../factory_io/Factory%20scenes) y OpenPLC se
comunica con ellas por Modbus TCP.



1. Descargue el instalador desde la [página de la prueba gratuita](https://factoryio.com/start-trial),
   que pide nombre y correo, o directamente desde el
   [archivo de descargas](https://factoryio.com/download-archive):
   [`factoryio-installer-latest.exe`](https://downloads.factoryio.com/fio/factoryio-installer-latest.exe)
   (versión 2.5.10, unos 280 MB).
2. Ejecute el instalador, acepte la ventana de permisos y deje las opciones por defecto
   ([instrucciones oficiales](https://docs.factoryio.com/installing/)).
3. Abra Factory I/O. Si no hay licencia, empieza sola la prueba de 30 días (necesita internet). Si
   tiene un número de serie o un código compartido (*share code*), actívelo en
   *File > Options > Licensing* ([licencias](https://docs.factoryio.com/manual/licensing/)).
4. Abra una escena del curso con doble clic en su archivo `.factoryio`.

   <img src="imagenes/factoryio_small_factory.jpg" alt="Factory I/O con la escena Small_Factory del curso" width="700">


