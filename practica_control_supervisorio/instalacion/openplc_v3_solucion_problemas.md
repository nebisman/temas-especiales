# OpenPLC Runtime v3 en Windows: solución de problemas y detalles

Complementa la [guía de instalación](guia_instalacion.md#instalación-de-openplc-runtime-v3-en-windows).

## Solución de problemas

| Problema | Qué hacer |
|---|---|
| El comando falla al descargar (`Invoke-WebRequest`) | Revise la conexión; en redes con proxy la descarga puede fallar. Pruebe a abrir en el navegador la dirección `https://raw.githubusercontent.com/...` del comando, o use la [instalación sin comando](#instalación-sin-comando). |
| Error `0x80370102` o un aviso de que falta la virtualización | En *Administrador de tareas > Rendimiento > CPU* debe decir *Virtualización: Habilitado*. Si dice *Deshabilitado*, actívela en la BIOS/UEFI (opción *Intel VT-x*, *AMD-V* o *SVM*) y ejecute de nuevo el comando. |
| Después de reiniciar, la instalación no siguió | Ejecute de nuevo el mismo comando. Sigue donde iba: no reinstala WSL ni descarga Ubuntu de nuevo. |
| La instalación falló dentro de WSL | Lea `C:\OpenPLCv3\instalacion.log` y el registro de OpenPLC con `wsl -d OpenPLC-v3 -- tail -n 50 /opt/OpenPLC_v3/install_log.txt`. Para empezar de cero, repita el comando con ` -Reinstall` al final (ver abajo). |
| <http://localhost:8080> no responde | Espere un minuto y recargue. Revise la ventana *OpenPLC Runtime v3*. Use *Detener* y luego *Iniciar*. Si otro programa usa el puerto 8080 de Windows, la página de OpenPLC no se ve: compruébelo con `Get-NetTCPConnection -LocalPort 8080 -State Listen`. |
| OpenPLC no se conecta con el simulador | Vea [Conectar con Factory I/O u Open Industry](#conectar-con-factory-io-u-open-industry). |
| Olvidó la clave de OpenPLC | Vuelva a poner la clave `openplc` con `wsl -d OpenPLC-v3 -u root -- sqlite3 /opt/OpenPLC_v3/webserver/openplc.db "UPDATE Users SET password='openplc' WHERE username='openplc'"`. |

`-Reinstall` borra la distribución `OpenPLC-v3`, con los programas y la configuración guardados en
OpenPLC, y la crea de nuevo. La última parte del comando queda `... -File $f -Reinstall`.

### Instalación sin comando

1. Descargue este repositorio (botón *Code > Download ZIP* en GitHub) y descomprímalo.
2. En `practica_control_supervisorio/instalacion`, haga doble clic en `instalar_openplc_v3.bat`. El
   `.bat` y el `.ps1` deben estar en la misma carpeta.

## Conectar con Factory I/O u Open Industry

En las prácticas, el simulador es un servidor Modbus TCP en Windows (Factory I/O en el puerto 502,
Open Industry en el 5020) y OpenPLC lo consulta como *Slave Device*. OpenPLC v3 corre dentro de WSL,
que es una máquina virtual. Windows llega a ella con `localhost` (por eso la página es
`localhost:8080`), pero dentro de OpenPLC la dirección `127.0.0.1` es la máquina virtual, no
Windows.

### Con la IP de la red del PC (recomendado)

Ponga el servidor Modbus del simulador en la tarjeta de red del PC (Wi-Fi o Ethernet) y use esa IP
en *Slave Devices*. Así se probó con la escena `banda_simple`: los pasos, con imágenes, están en
[Conectar la escena `banda_simple` con OpenPLC v3](guia_instalacion.md#conectar-la-escena-banda_simple-con-openplc-v3).

* El PC debe estar conectado a una red. Si cambia de red, la IP puede cambiar: actualícela en el
  dispositivo de OpenPLC.
* La primera vez que el simulador abre su servidor, Windows pregunta si le permite usar la red:
  marque las redes privadas y públicas y pulse *Permitir acceso*.
* No hace falta tocar el servidor Modbus de OpenPLC: escucha dentro de WSL y no choca con el de
  Factory I/O.

### Modo espejo (opcional, Windows 11 22H2 o posterior)

En este modo WSL comparte la red de Windows y `127.0.0.1` funciona igual que con un PLC instalado
en Windows. Como también comparten los puertos, desactive antes el servidor Modbus de OpenPLC: en
*Settings*, desmarque *Enable Modbus Server* y pulse *Save changes*.

1. Abra el archivo de configuración de WSL (si no existe, el Bloc de notas ofrece crearlo):

   ```powershell
   notepad "$env:USERPROFILE\.wslconfig"
   ```

   Escriba esto y guarde. Si el archivo ya tenía una sección `[wsl2]`, agregue solo la segunda
   línea dentro de ella.

   ```ini
   [wsl2]
   networkingMode=mirrored
   ```

2. Reinicie WSL con `wsl --shutdown` y abra *Iniciar OpenPLC v3*.
3. En Factory I/O, ponga el servidor Modbus en el adaptador *Loopback* (`127.0.0.1`). En OpenPLC,
   en *Slave Devices*, use IP `127.0.0.1`, puerto 502 (Open Industry: 5020) y Slave ID 1.

El cambio afecta a todas las distribuciones de WSL del equipo, por ejemplo la de Docker Desktop.
Para deshacerlo, borre la línea `networkingMode=mirrored` y ejecute `wsl --shutdown`. Si su Windows
no admite el modo espejo, WSL muestra un aviso y sigue en el modo normal; en ese caso use la IP de la
red del PC.

### Si también tiene OpenPLC Runtime v4

Las dos versiones pueden estar instaladas a la vez (v3 en <http://localhost:8080>, v4 en
<https://localhost:8443>). No las conecte a la misma escena al mismo tiempo, porque las dos
escribirían las mismas salidas.

## Cargar un programa

1. En *Programs*, elija el `.st` (por ejemplo, uno de
   [`factory_io/ST_generated`](../factory_io/ST_generated)) y pulse *Upload Program*. Póngale un
   nombre y pulse *Upload program*: OpenPLC lo compila.
2. En *Slave Devices*, agregue el simulador (ver la sección anterior).
3. En *Dashboard*, pulse *Start PLC*.

OpenPLC no arranca con Windows: use *Iniciar OpenPLC v3* en cada sesión. Si cierra la ventana
*OpenPLC Runtime v3*, OpenPLC puede detenerse.

## Qué hace el instalador

1. Instala WSL2 si el equipo no lo tiene y, si Windows debe reiniciarse, deja programado que la
   instalación continúe al iniciar sesión.
2. Descarga la imagen oficial de Ubuntu 22.04 para WSL (unos 330 MB), comprueba su SHA256 y crea con
   ella la distribución `OpenPLC-v3`, con su disco en `C:\OpenPLCv3\disco`.
3. Activa systemd en la distribución.
4. Descarga OpenPLC v3 desde <https://github.com/thiagoralves/OpenPLC_v3> y lo compila con
   `./install.sh linux`. Es el paso más largo (10 a 20 minutos).
5. Crea los lanzadores en `C:\OpenPLCv3` y los accesos directos en el Escritorio.
6. Arranca OpenPLC, espera a que <http://localhost:8080> responda y abre el navegador.

El comando de la guía descarga el instalador en `C:\OpenPLCv3` y lo ejecuta con
`-ExecutionPolicy Bypass`, que vale solo para esa ejecución: no cambia la política de scripts del
equipo. Como ejecuta con permisos de administrador un script descargado de internet, si quiere, lea
antes [el script](instalar_openplc_v3.ps1).

Archivos en `C:\OpenPLCv3`:

| Archivo o carpeta | Qué es |
|---|---|
| `Iniciar_OpenPLC_v3.bat`, `Detener_OpenPLC_v3.bat` | Los lanzadores de los accesos directos |
| `instalar_openplc_v3.ps1` | El instalador |
| `instalacion.log` | Registro de la instalación |
| `disco\` | Disco virtual de la distribución. No lo borre mientras la use |
| `descargas\` | Imagen de Ubuntu descargada. Puede borrarse al terminar |
| `run_openplc.sh`, `setup_openplc.sh` | Scripts internos que usan los lanzadores y el instalador |

## Desinstalar

En PowerShell **como administrador**:

```powershell
wsl --unregister OpenPLC-v3
Remove-Item -Recurse -Force C:\OpenPLCv3
Remove-Item "$env:PUBLIC\Desktop\Iniciar OpenPLC v3.lnk", "$env:PUBLIC\Desktop\Detener OpenPLC v3.lnk"
```

`wsl --unregister` borra la distribución y todo lo que tiene dentro. WSL queda instalado en Windows.
