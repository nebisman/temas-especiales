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


Si algo falla, vea la [solución de problemas](openplc_v3_solucion_problemas.md#solución-de-problemas).

## Repositorio de la práctica

Las escenas, los notebooks y los programas de la práctica están en el repositorio
<https://github.com/nebisman/temas-especiales>, en la carpeta `practica_control_supervisorio`.

1. Abra **PowerShell**, pegue este comando, que es una sola línea, y pulse Enter:

   ```powershell
   $d="$HOME\temas-especiales"; if (Test-Path $d) { "Ya existe $d" } else { $ProgressPreference='SilentlyContinue'; [Net.ServicePointManager]::SecurityProtocol='Tls12'; $z="$env:TEMP\temas-especiales.zip"; Invoke-WebRequest -UseBasicParsing 'https://github.com/nebisman/temas-especiales/archive/refs/heads/main.zip' -OutFile $z; Expand-Archive $z $HOME -Force; Rename-Item "$HOME\temas-especiales-main" 'temas-especiales'; Remove-Item $z; explorer $d }
   ```

2. En unos segundos se abre la carpeta `temas-especiales`, dentro de su carpeta de usuario
   (`C:\Users\<usuario>\temas-especiales`). No hacen falta permisos de administrador ni Git.

Si la carpeta ya existe, el comando no la toca y solo avisa `Ya existe`. Para bajar una versión
nueva, cámbiele el nombre a la carpeta y repita el comando.

Si tiene Git, puede clonar el repositorio con
`git clone https://github.com/nebisman/temas-especiales.git "$HOME\temas-especiales"` y
actualizarlo después con `git pull` dentro de la carpeta.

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

## Conectar la escena `banda_simple` con OpenPLC v3

En [`banda_simple.factoryio`](../factory_io/Factory%20scenes/banda_simple.factoryio) un emisor deja
cajas en una banda, y el programa
[`Banda_simple_emisor.st`](../factory_io/ST_generated/Banda_simple_emisor.st) lo controla. Factory
I/O es el servidor Modbus y OpenPLC lo consulta como *Slave Device*:

| Señal | Factory I/O | OpenPLC |
|---|---|---|
| `SensorInicio` | Input 0 | `%IX100.0` |
| `SensorFin` | Input 1 | `%IX100.1` |
| `Banda` | Coil 0 | `%QX100.0` |
| `Emisor` | Coil 1 | `%QX100.1` |
| `Remover` | Coil 2 | `%QX100.2` |




**En Factory I/O**

1. Abra `banda_simple.factoryio` y pulse *File > Drivers* (F4). La escena ya trae el driver
   *Modbus TCP/IP Server* con las señales asignadas. La marca verde indica que el servidor está
   activo, y sobre la columna de entradas aparecen su IP y su puerto; anótelos (en la imagen,
   `192.168.0.9:502`).

   <img src="imagenes/factoryio_banda_simple_drivers.jpg" alt="Driver Modbus TCP/IP Server de Factory I/O con SensorInicio y SensorFin en Input 0 y 1, y Banda, Emisor y Remover en Coil 0, 1 y 2" width="800">

2. Si la IP es `127.0.0.1`, pulse *CONFIGURATION* y en *Network adapter* elija la tarjeta de red del
   PC (Wi-Fi o Ethernet). Deje *Port* en 502 y *Slave ID* en 1.

   <img src="imagenes/factoryio_modbus_server_config.jpg" alt="Configuración del servidor Modbus TCP/IP de Factory I/O: Host 192.168.0.9, puerto 502, Slave ID 1 y adaptador de red Wi-Fi" width="550">

3. Si Windows pregunta si permite que Factory I/O use la red, marque las redes privadas y públicas y
   pulse *Permitir acceso*.

**En OpenPLC** (<http://localhost:8080>)


1. En *Slave Devices*, pulse *Add new device*, llénelo como en la imagen con la IP de Factory I/O y
   pulse *Save device*. Con 20 entradas, 20 bobinas y 2 registros de cada tipo, este dispositivo
   sirve para todas las escenas de Factory I/O del curso. Las de Open Industry Project necesitan
   otro dispositivo (puerto 5020, direcciones desde 800), descrito en
   [`open_industry/README.md`](../open_industry/README.md#con-openplc-runtime).

   <img src="imagenes/openplc_v3_dispositivo_factoryio.png" alt="Dispositivo FactoryIO en OpenPLC: Generic Modbus TCP Device, Slave ID 1, IP 192.168.0.9, puerto 502, Discrete Inputs y Coils desde 0 con tamaño 20, y Input Registers y Holding Registers (lectura y escritura) desde 0 con tamaño 2" width="650">

2. En *Programs*, elija `factory_io/ST_generated/Banda_simple_emisor.st` y pulse *Upload Program*.
   Póngale un nombre, pulse *Upload program* y, cuando diga *Compilation finished successfully!*,
   pulse *Go to Dashboard*.
3. Pulse *Start PLC*. En *Runtime Logs* debe aparecer `Connected to MB device FactoryIO`.

   <img src="imagenes/openplc_v3_dashboard_banda_simple.png" alt="Dashboard de OpenPLC con Banda_simple_emisor en marcha y el registro Connected to MB device FactoryIO" width="650">

**Poner en marcha.** En Factory I/O pulse ▶ (*Run*). La banda arranca y el emisor saca una caja; saca
la siguiente solo cuando la anterior baja por la rampa.

Si el registro repite `Device FactoryIO is disconnected`, revise que la IP del dispositivo en OpenPLC
sea la que muestra Factory I/O (cambia si el PC se conecta a otra red) y que el driver de Factory
I/O tenga la marca verde.

## Instalación de Open Industry Project

[Open Industry Project](https://www.openindustryproject.org/) (OIP) es un simulador industrial libre
(licencia MIT), parecido a Factory I/O. Las escenas del curso están en
[`open_industry`](../open_industry).

1. Descargue y ejecute el
   [instalador para Windows](https://downloads.openindustryproject.org/desktop/Open-Industry-Project-Setup.exe)
   (versión 2026.11.17, unos 140 MB). La aplicación se actualiza sola. Para Linux hay un
   [`.deb`](https://downloads.openindustryproject.org/desktop/open-industry-project_amd64.deb) y un
   [AppImage](https://downloads.openindustryproject.org/desktop/Open-Industry-Project.AppImage).
2. Abra la escena con doble clic en
   [`open_industry/banda_simple.oip`](../open_industry/banda_simple.oip), o desde OIP con
   *File > Import Project…* (Ctrl+O).

   <img src="imagenes/oip_menu_import.png" alt="Menú File de Open Industry Project con la opción Import Project… (Ctrl+O)" width="350">

3. Pulse ▶ (*Start Simulation*). La escena trae el programa del notebook en el PLC propio de OIP: el
   emisor saca una caja y saca la siguiente solo cuando la anterior pasa el segundo sensor. El
   *Despawner* cuenta las cajas que salen.

   <img src="imagenes/oip_banda_simple.jpg" alt="Open Industry Project con la escena banda_simple en marcha: una caja en la banda y el Despawner con 2 cajas" width="800">

   El aviso *1 tag not connected between the program and the parts* es normal: es `%QX100.2`
   (`Remover`), que en OIP no se conecta porque el *Despawner* retira las cajas siempre.

OIP también funciona sin instalar, en el navegador (<https://www.openindustryproject.org/app/>), pero
desde allí no se conecta con OpenPLC. Para conectar la escena con OpenPLC, vea
[`open_industry/README.md`](../open_industry/README.md#con-openplc-runtime).


