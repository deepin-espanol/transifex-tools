#!/bin/bash

#-This is a bash script for use with transifex


#-==============================================================================
#-                      undo_last_patch-translations.sh
#-
#-  Author  : Isaías Gatjens M - Twitter @igatjens
#-  Version : v0.3
#-  License : Distributed under the terms of GNU GPL version 2 or later
#-
#-
#-  notes   : Restaura, para cada archivo parchado, el respaldo más reciente
#-            (<archivo>_<fecha>). Solo toca los archivos de cada recurso,
#-            aunque varios recursos compartan carpeta.
#-            Restores, for each patched file, its latest backup
#-            (<file>_<date>). Only touches each resource's own files, even
#-            when several resources share a folder.
#-==============================================================================

#Ejecutar desde la carpeta del script - #Run from the script folder
cd "$(dirname "$0")" || exit 1

MO_FILES_OS_DIR=/usr/share/locale/

#Listar los archivos parchados de un recurso (los que tienen respaldo)
#List a resource's patched files (the ones with a backup)
#  $1 DIR_SYSTEM  $2 nombre de archivo sin extensión - file name without extension
patched_files () {
	local DIR_SYSTEM=$1
	local NAME=$2

	{
		if [[ "$DIR_SYSTEM" == *LC_MESSAGES* ]]; then
			ls -d "$DIR_SYSTEM$NAME".mo_* 2> /dev/null
		else
			ls -d "$DIR_SYSTEM$NAME"_*.qm_* 2> /dev/null
		fi
		ls -d "$MO_FILES_OS_DIR"*/LC_MESSAGES/"$NAME".mo_* 2> /dev/null
	} | sed -E 's/\.(qm|mo)_[^/]*$/.\1/' | sort -u
}

#Obtener la lista de recursos parchados - Get the patched resource list
LIST_OF_PATCH=$(grep -E -v "^ *#|none" os_translations.conf | sed -e 's/  *//g; s/\t\t*/;/g')

COUNT=1
TOTAL_RESOURCES=$( echo $LIST_OF_PATCH | wc -w)

#Para cada recurso - For each resource
for i in $LIST_OF_PATCH; do

	RESOURCE=$(echo "$i" | cut -d ";" -f 1)
	DIR_SYSTEM=$(echo "$i" | cut -d ";" -f 2)
	APP_NAME=$(echo "$i" | cut -d ";" -f 3)
	FIX_APP_NAME=$(echo "$i" | cut -d ";" -f 4)

	#Mismo nombre que usa patch-translations.sh - Same name patch-translations.sh uses
	NAME=${FIX_APP_NAME:-${RESOURCE#*.}}

	echo "==============================================="
	echo "${FIX_APP_NAME:-$APP_NAME} $COUNT of $TOTAL_RESOURCES"
	echo "-----------------------------------------------"

	FOUND=0
	while read -r PATCHED_FILE; do
		[[ $PATCHED_FILE ]] || continue

		#Respaldo más reciente - Latest backup
		LAST_BACKUP_PATCH=$(ls -d "$PATCHED_FILE"_* 2> /dev/null | sort -r | sed -n 1p)

		if [[ $LAST_BACKUP_PATCH ]]; then
			FOUND=1
			echo "$LAST_BACKUP_PATCH → $PATCHED_FILE"
			sudo mv -f "$LAST_BACKUP_PATCH" "$PATCHED_FILE"
		fi
	done < <(patched_files "$DIR_SYSTEM" "$NAME")

	if [[ "$FOUND" -eq 0 ]]; then
		echo "No patch backup found"
	fi

	echo -e "===============================================\n\n"

	let COUNT=COUNT+1

done
