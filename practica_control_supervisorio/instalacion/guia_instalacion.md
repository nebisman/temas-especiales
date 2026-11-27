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
3. En <http://localhost:8080>, entre con usuario `openplc` y clave `openplc`, y cambie la clave en
   *Users*. OpenPLC v3 guarda las claves sin cifrar: no use una que use en otros sitios.

   <img src="imagenes/openplc_v3_login.png" alt="Página de inicio de sesión de OpenPLC v3 en http://localhost:8080" width="500">

Para usarlo, abra **Iniciar OpenPLC v3** y deje abierta su ventana mientras trabaja. Para apagarlo,
use **Detener OpenPLC v3**.

Para conectarlo con Factory I/O u Open Industry, en *Slave Devices* no use `127.0.0.1`: OpenPLC v3
corre dentro de WSL y allí esa dirección no es Windows. Vea
[cómo conectarlo](openplc_v3_solucion_problemas.md#conectar-con-factory-io-u-open-industry).

Si algo falla, vea la [solución de problemas](openplc_v3_solucion_problemas.md#solución-de-problemas).
