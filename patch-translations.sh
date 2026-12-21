#!/bin/bash

#-This is a bash script for use with transifex


#-==============================================================================
#-                            patch-translations.sh
#-
#-  Author  : Isaías Gatjens M - Twitter @igatjens
#-  Version : v0.3
#-  License : Distributed under the terms of GNU GPL version 2 or later
#-
#-
#-  notes   : Antes de reemplazar un archivo del sistema se guarda como
#-            <archivo>_<fecha>. Si el archivo del sistema ya es idéntico
#-            no se toca, así que repetir el parche no acumula respaldos.
#-            Before replacing a system file it is saved as <file>_<date>.
#-            Identical system files are left alone, so patching again does
#-            not pile up backups.
#-==============================================================================

#Ejecutar desde la carpeta del script - #Run from the script folder
cd "$(dirname "$0")" || exit 1

TRANSLATIONS_DIR=$(pwd)/translations/
MO_FILES_OS_DIR=/usr/share/locale/

#Misma fecha para todos los respaldos de este parche - Same date for every backup of this patch
STAMP=$(date +%Y-%m-%d_%H.%M.%S)

#Instalar un archivo en el sistema respaldando el anterior - Install a file in the system backing up the old one
#  $1 archivo nuevo - new file
#  $2 archivo del sistema - system file
install_file () {
	local NEW_FILE=$1
	local OS_FILE=$2

	if [[ -f "$OS_FILE" ]]; then
		if cmp -s "$NEW_FILE" "$OS_FILE"; then
			echo "Unchanged: $OS_FILE"
			return 0
		fi
		echo "Backup $OS_FILE → ${OS_FILE}_$STAMP"
		sudo mv "$OS_FILE" "${OS_FILE}_$STAMP" || return 1
	else
		echo "Notice: The $OS_FILE file does not exist"
	fi

	echo "Copy ${NEW_FILE##*/} → $OS_FILE"
	sudo cp "$NEW_FILE" "$OS_FILE"
}

#Obtener la lista de recursos para parchar - Get the patch resource list
LIST_OF_PATCH=$(grep -E -v "^ *#|none" os_translations.conf | sed -e 's/  *//g; s/\t\t*/;/g')

COUNT=1
TOTAL_RESOURCES=$( echo $LIST_OF_PATCH | wc -w)

#Para cada recurso - For each resource
for i in $LIST_OF_PATCH; do

	RESOURCE=$(echo "$i" | cut -d ";" -f 1)
	DIR_RESOURCES=$TRANSLATIONS_DIR$RESOURCE/
	DIR_SYSTEM=$(echo "$i" | cut -d ";" -f 2)
	APP_NAME=$(echo "$i" | cut -d ";" -f 3)
	FIX_APP_NAME=$(echo "$i" | cut -d ";" -f 4)

	#Nombre con el que generate-translations.sh crea los .qm y .mo - Name generate-translations.sh gives the .qm and .mo files
	GENERATED_NAME=${RESOURCE#*.}

	echo "==============================================="
	echo "${FIX_APP_NAME:-$APP_NAME} $COUNT of $TOTAL_RESOURCES"
	echo "-----------------------------------------------"

	if [[ ! -d "$DIR_RESOURCES" ]]; then
		echo "Error: Folder $DIR_RESOURCES does not exist."

	else

		#Si el destino no es /usr/share/locale/ entonces parche los archivos .qm
		#If the destination is not /usr/share/locale/ then patch the .qm files
		if [[ "$DIR_SYSTEM" != *LC_MESSAGES* ]]; then

			QM_FILES=( "$DIR_RESOURCES"*.qm )

			if [[ ! -d "$DIR_SYSTEM" ]]; then
				echo "Error: Folder $DIR_SYSTEM does not exist."
			elif [[ ! -f "${QM_FILES[0]}" ]]; then
				echo "Notice: .qm files not found in $DIR_RESOURCES"
			else
				for QM_FILE in "${QM_FILES[@]}"; do
					NAME_FILE=${QM_FILE##*/}

					#Si hay FIX_APP_NAME se cambia el nombre: app_es.qm → fix_es.qm
					#If there is a FIX_APP_NAME the name changes: app_es.qm → fix_es.qm
					if [[ $FIX_APP_NAME ]]; then
						NAME_FILE=$FIX_APP_NAME${NAME_FILE#"$GENERATED_NAME"}
					fi

					install_file "$QM_FILE" "$DIR_SYSTEM$NAME_FILE"
				done
			fi
		fi


		#Archivos .mo: translations/<recurso>/<idioma>/LC_MESSAGES/*.mo
		MO_FILES=( "$DIR_RESOURCES"*/LC_MESSAGES/*.mo )

		if [[ -f "${MO_FILES[0]}" ]]; then
			echo -e "\nPatching .mo files"
			echo "-----------------------------------------------"

			for MO_FILE in "${MO_FILES[@]}"; do
				NAME_FILE=${MO_FILE##*/}
				LANGUAGE_DIR=${MO_FILE#"$DIR_RESOURCES"}
				LANGUAGE_DIR=${LANGUAGE_DIR%%/*}

				#Si hay FIX_APP_NAME aplicar FIX_APP_NAME - If there is a FIX_APP_NAME apply it
				if [[ $FIX_APP_NAME ]]; then
					NAME_FILE=$FIX_APP_NAME.mo
				fi

				OS_DIR=$MO_FILES_OS_DIR$LANGUAGE_DIR/LC_MESSAGES/

				if [[ -d "$OS_DIR" ]]; then
					install_file "$MO_FILE" "$OS_DIR$NAME_FILE"
				else
					echo "Error: Folder $OS_DIR does not exist."
				fi
			done
		fi
	fi

	echo -e "===============================================\n\n"

	let COUNT=COUNT+1

done
