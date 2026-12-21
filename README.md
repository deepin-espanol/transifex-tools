# transifex-tools
Tools to download, backup compare and patch translations of Transifex.

Herramientas para descargar, respaldar, comparar y parchar traducciones de Transifex.

<table style="width:100%">
  <tr>
    <th>
      <img src="https://raw.githubusercontent.com/igatjens/transifex-tools/master/screenshot/file_manager_0001.png" width="400px" height="auto" alt="1" border="0">
    </th>
    <th>
      <img src="https://raw.githubusercontent.com/igatjens/transifex-tools/master/screenshot/file_manager_0004.png" width="400px" height="auto" alt="1" border="0">
    </th>
  </tr>
  <tr>
    <td>
      <img src="https://raw.githubusercontent.com/igatjens/transifex-tools/master/screenshot/terminal_0002.png" width="400px" height="auto" alt="1" border="0">
    </td>
    <td>
      <img src="https://raw.githubusercontent.com/igatjens/transifex-tools/master/screenshot/terminal_0010.png" width="400px" height="auto" alt="1" border="0">
    </td>
  </tr>

</table>


# English


## Get token
You must obtain a token to log into Transifex from the console. The client needs a Transifex API token to authenticate. If you don't already have a token, you can generate one at https://app.transifex.com/user/settings/api/.

**The token is a credential to access your Transifex account, be careful and do not share it with anyone.**


## Install dependencies

`sudo apt install git curl diffutils diffuse gettext qt6-l10n-tools`

On systems with Qt5 only, use `qttools5-dev-tools` instead of `qt6-l10n-tools`. `generate-translations.sh` finds `lrelease` automatically (Qt5 or Qt6); to force a specific one, run `LRELEASE=/path/to/lrelease ./generate-translations.sh`.


## Install client
These scripts use the current Transifex client (`tx`, written in Go). The old Python client (`pip install transifex-client`) is discontinued and no longer works with Transifex.

Install it in `~/.local/bin` with the following commands. The installer downloads `tx` into the current folder and adds that folder to your `PATH`.

`mkdir -p ~/.local/bin && cd ~/.local/bin`

`curl -o- https://raw.githubusercontent.com/transifex/cli/master/install.sh | bash`

Close and reopen the terminal, then check the installed version:

`tx --version`


## Update client
To update the client, run the install commands again.


## Start client

You don't need to run `tx init` by hand: **`tx-configure.sh`** does it. The first time `tx` contacts Transifex it asks for your API token and saves it in `~/.transifexrc`. You can also pass it with the `TX_TOKEN` environment variable.

**The file `~/.transifexrc` contains the token and your Transifex access credentials, be careful and do not share it with anyone.**


## Create project repository

Create a folder where you will download the translations and download the files by cloning the repository with the following command.

`git clone https://github.com/igatjens/transifex-tools.git`

Assign scripts execution permissions with the following command.

`cd transifex-tools/ && chmod +x *.sh`

Run **`tx-configure.sh`** to configure all projects.

The configuration is saved in the **`.tx`** folder.

The downloaded files are:

1. `projects.conf`
2. `tx-configure.sh`
3. `tx-download.sh`
4. `backup-resources.sh`
5. `compare.sh`
6. `generate-translations.sh`
7. `os_translations.conf`
8. `check_os_tranlations_config.sh`
9. `patch-translations.sh`
10. `undo_last_patch-translations.sh`
11. `show_patch-translations.sh`

**`projects.conf`** contains the project list, one project per line in the following format.

`project_name = project_URL`

If you need to add or remove projects, edit **`projects.conf`**.

**`os_translations.conf`** contains the index you specify:
1. The location of the translations downloaded from
transifex.
2. The location of the translations to be patched.
3. The name of the application in transifex
4. If the name of the application in transifex does not match the name of the application in the operating system, the correct name used in the operating system is added.

Many resources that Transifex syncs from GitHub have a hash as their name, for example `deepin-music.eb7977c74e7ed6dbb461f58b48c8cbc9`. Their real name is in the `resource_name` line of `.tx/config` (`translations/deepin-music_en_US.ts (master)`). For these resources, column 3 is the hash and column 4 (FIX_APP_NAME) is required, so the files are installed as `deepin-music_es.qm` and not with the hash name. When an application has both an old resource and one synced from GitHub, use the one that matches the installed version.

**`check_os_tranlations_config.sh`** helps find errors in **`os_translations.conf`**. For hash resources it shows the real name next to them, for example `deepin-album.3c67c590… (deepin-album)`.


## Download translations
Run **`tx-download.sh`** to download translations for all projects. Press **I** to download only the resources that are installed in the system (those with a destination in **`os_translations.conf`**).

Translations are downloaded to the folder **`translations`**.


## Backup resource
Run **`backup-resources.sh`** and it will create a copy of all the projects in the folder **`backup`**.


## Compare
Run **`compare.sh`** to compare resources between backups and the current translation, and find the resources that have changes.


## Generate translations
Run **`generate-translations.sh`** to generate the .qm and .mo binary files, these are the files used in the system.


## Patch Deepin translations
Run **`patch-translations.sh`** to back up the .qm and .mo binary files, and then add the new translations to the
operating system and Deepin applications.

Each replaced system file is saved next to it as `<file>_<date>`. Files that are already identical are left alone, so running the patch again does not pile up backups.

Run **`show_patch-translations.sh`** to list the patched files and their backups, newest first.


## Undo the last Deepin translation patch
Run **`undo_last_patch-translations.sh`** to undo the last translation patch. Each run goes back one step: it restores the latest backup of every patched file.



# Español

## Obtener token
Debe obtener un token para iniciar sesión en Transifex por consola. El cliente necesita un token API de Transifex para autenticarse. Si aún no tiene un token, puede generar uno en https://app.transifex.com/user/settings/api/.

**El token es una credencial de acceso a su cuenta de Transifex, sea cuidadoso y no la comparta con nadie.**


## Instalar dependencias

`sudo apt install git curl diffutils diffuse gettext qt6-l10n-tools`

En sistemas que solo tienen Qt5, use `qttools5-dev-tools` en lugar de `qt6-l10n-tools`. `generate-translations.sh` encuentra `lrelease` automáticamente (Qt5 o Qt6); para forzar uno en concreto, ejecute `LRELEASE=/ruta/a/lrelease ./generate-translations.sh`.


## Instalar cliente
Estos scripts usan el cliente actual de Transifex (`tx`, escrito en Go). El cliente antiguo en Python (`pip install transifex-client`) está descontinuado y ya no funciona con Transifex.

Instálelo en `~/.local/bin` con los siguientes comandos. El instalador descarga `tx` en la carpeta actual y la agrega a su `PATH`.

`mkdir -p ~/.local/bin && cd ~/.local/bin`

`curl -o- https://raw.githubusercontent.com/transifex/cli/master/install.sh | bash`

Cierre y vuelva a abrir la terminal, y compruebe la versión instalada:

`tx --version`


## Actualizar cliente
Para actualizar el cliente, vuelva a ejecutar los comandos de instalación.


## Iniciar cliente

No hace falta ejecutar `tx init` a mano: **`tx-configure.sh`** lo hace. La primera vez que `tx` se conecte a Transifex le pedirá su token API y lo guardará en `~/.transifexrc`. También puede pasarlo con la variable de entorno `TX_TOKEN`.

**El archivo `~/.transifexrc` contiene el token y sus credenciales de acceso a Transifex, sea cuidadoso y no lo comparta con nadie.**


## Crear repositorio de proyectos

Cree una carpeta donde vaya a descargar las traducciones y descargue los archivo clonando el repositorio con el siguiente comando.

`git clone https://github.com/igatjens/transifex-tools.git`

Asigne permisos de ejecución a los scripts con el siguiente comando.

`cd transifex-tools/ && chmod +x *.sh`

Ejecute **`tx-configure.sh`** para configurar todos los proyectos.

La configuración se guarda en la carpeta **`.tx`**.

Los archivos descargados son:

1. `projects.conf`
2. `tx-configure.sh`
3. `tx-download.sh`
4. `backup-resources.sh`
5. `compare.sh`
6. `generate-translations.sh`
7. `os_translations.conf`
8. `check_os_tranlations_config.sh`
9. `patch-translations.sh`
10. `undo_last_patch-translations.sh`
11. `show_patch-translations.sh`

**`projects.conf`** contiene la lista de proyectos, un proyecto por línea con el siguiente formato.

`nombre_del_proyecto = URL_del_proyecto`

Si necesita agregar o quitar proyectos, edite **`projects.conf`**.

**`os_translations.conf`** contiene el índice que especifica:
1. La ubicación de las traducciones descargadas desde
transifex.
2. La ubicación de las traducciones que se parcharán.
3. El nombre de la aplicación en transifex
4. Si el nombre de la aplicación en transifex no coincide con el nombre de la aplicación en el sistema operativo, se agrega el nombre correcto usado en el sistema operativo.

Muchos recursos que Transifex sincroniza desde GitHub tienen un hash como nombre, por ejemplo `deepin-music.eb7977c74e7ed6dbb461f58b48c8cbc9`. Su nombre real está en la línea `resource_name` de `.tx/config` (`translations/deepin-music_en_US.ts (master)`). En estos recursos la columna 3 es el hash y la columna 4 (FIX_APP_NAME) es obligatoria, para que los archivos se instalen como `deepin-music_es.qm` y no con el nombre hash. Si una aplicación tiene un recurso antiguo y otro sincronizado desde GitHub, use el que corresponda a la versión instalada.

**`check_os_tranlations_config.sh`** ayuda a encontrar errores en **`os_translations.conf`**. En los recursos hash muestra al lado su nombre real, por ejemplo `deepin-album.3c67c590… (deepin-album)`.


## Descargar traducciones
Ejecute **`tx-download.sh`** para descargar las traducciones de todos los proyectos. Pulse **I** para descargar solo los recursos que se instalan en el sistema (los que tienen destino en **`os_translations.conf`**).

Las traducciones se descargan en la carpeta **`translations`**.


## Crear respaldo de recursos
Ejecute **`backup-resources.sh`** y creará una copia de todos los proyectos en la carpeta **`backup`**.


## Comparar
Ejecute **`compare.sh`** para comparar recursos entre los respaldos y la traducción actual, y busca los recursos que tienen cambios.


## Generar traducciones
Ejecute **`generate-translations.sh`** para generar los archivos binarios .qm y .mo, estos son los archivos que se usan en el sistema.


## Parchar traducciones de Deepin
Ejecute **`patch-translations.sh`** para respaldar los archivos binarios .qm y .mo, y luego agregar las nuevas traducciones al 
sistema operativo y a las aplicaciones de Deepin.

Cada archivo del sistema que se reemplaza se guarda a su lado como `<archivo>_<fecha>`. Los archivos que ya son idénticos no se tocan, así que volver a parchar no acumula respaldos.

Ejecute **`show_patch-translations.sh`** para ver los archivos parchados y sus respaldos, del más reciente al más antiguo.


## Deshacer el último parche de traducciones de Deepin
Ejecute **`undo_last_patch-translations.sh`** para deshacer el último parche de traducciones. Cada ejecución retrocede un paso: restaura el respaldo más reciente de cada archivo parchado.
