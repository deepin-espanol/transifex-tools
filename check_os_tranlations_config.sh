#!/bin/bash

#-This is a bash script for use with transifex


#-==============================================================================
#-                      check_system_tranlations_config.sh
#-
#-  Author  : Isaías Gatjens M - Twitter @igatjens
#-  Version : v0.2
#-  License : Distributed under the terms of GNU GPL version 2 or later
#-
#-
#-  notes   : 
#-==============================================================================


#Ejecutar desde la carpeta del script - #Run from the script folder
cd "$(dirname "$0")" || exit 1


#Recursos configurados en .tx/config (los que descarga tx-download.sh)
#Resources configured in .tx/config (the ones tx-download.sh downloads)
TX_RESOURCES=$(grep -E '^file_filter *= *translations/' .tx/config | sed -E 's|^file_filter *= *translations/||; s|/.*$||' | sort -u)

#Recursos de os_translations.conf, sin comentarios ni líneas vacías
#Resources in os_translations.conf, without comments or blank lines
CONF_RESOURCES=$(grep -E -v '^ *(#|$)' os_translations.conf | cut -f 1 | sort -u)


#Nombre legible de cada recurso: <carpeta><TAB><nombre>. Los recursos que vienen de la
#integración con GitHub tienen un slug hash, así que el nombre se saca de resource_name:
#"translations/deepin-music_en_US.ts (master)" → deepin-music
#Readable name of each resource: <folder><TAB><name>. Resources coming from the GitHub
#integration have a hash slug, so the name is taken from resource_name.
TX_NAMES=$(awk '
	/^file_filter/ { folder = $0; sub(/^file_filter *= *translations\//, "", folder); sub(/\/.*$/, "", folder) }
	/^resource_name/ {
		name = $0; sub(/^resource_name *= */, "", name)
		slug = folder; sub(/^[^.]*\./, "", slug)
		if (slug !~ /^[0-9a-f]{32}$/) next
		branch = ""
		if (match(name, / *\((branch +)?[^)]*\)$/)) {
			branch = substr(name, RSTART, RLENGTH); name = substr(name, 1, RSTART - 1)
			sub(/^ *\((branch +)?/, "", branch); sub(/\)$/, "", branch)
		}
		sub(/^.*\//, "", name); sub(/\.[^.]*$/, "", name); sub(/_en(_[A-Z][A-Z])?$/, "", name)
		if (branch != "" && branch != "master") name = name " (" branch ")"
		print folder "\t" name
	}' .tx/config)


echo "==============================================="
echo "Resources in .tx/config missing in os_translations.conf"
echo "(Suggested DIR_SYSTEM: only a hint found in this system, check it before using it)"
echo "(Hash resources: the name comes from the source file; set FIX_APP_NAME to it)"
echo "-----------------------------------------------"
for RESOURCE in $(comm -23 <(echo "$TX_RESOURCES") <(echo "$CONF_RESOURCES")); do
	#Nombre sin proyecto ni prefijo de rama (m20--, m23--, ...) - Name without project nor branch prefix
	NAME=${RESOURCE#*.}
	NAME=${NAME##*--}
	LABEL=""

	#Recurso con slug hash: usar el nombre del archivo de origen - Hash slug: use the source file name
	SOURCE_NAME=$(awk -F '\t' -v r="$RESOURCE" '$1 == r { print $2; exit }' <<< "$TX_NAMES")
	if [[ $SOURCE_NAME ]]; then
		NAME=${SOURCE_NAME%% (*}
		LABEL=" ($SOURCE_NAME)"
	fi
	SUGGESTION=""

	#Los lanzadores (desktop) no tienen archivo de traducción propio - Launchers have no translation file of their own
	if [[ ! $NAME =~ desktop ]]; then
		QM=$(ls -d /usr/share/*/translations/"$NAME"_*.qm /usr/share/*/*/translations/"$NAME"_*.qm /usr/share/*/translations/*/"$NAME"_*.qm 2> /dev/null | head -n 1)
		if [[ $QM ]]; then
			SUGGESTION="${QM%/*}/"
		elif ls /usr/share/locale/*/LC_MESSAGES/"$NAME".mo > /dev/null 2>&1; then
			SUGGESTION="/usr/share/locale/ (.mo $NAME)"
		fi
	fi

	if [[ $SUGGESTION ]]; then
		echo "$RESOURCE$LABEL  →  $SUGGESTION"
	else
		echo "$RESOURCE$LABEL"
	fi
done
echo -e "===============================================\n\n"


echo "==============================================="
echo "Resources in os_translations.conf that are not in .tx/config"
echo "-----------------------------------------------"
comm -13 <(echo "$TX_RESOURCES") <(echo "$CONF_RESOURCES")
echo -e "===============================================\n\n"


echo "==============================================="
echo Resources that are launchers
echo "-----------------------------------------------"
grep none os_translations.conf | cut -f 1 | grep -E  "(desktop|desktop-ts|desktopts)$"
echo -e "===============================================\n\n"


echo "==============================================="
echo Resources without DIR_SYSTEM assigned
echo "-----------------------------------------------"
grep none os_translations.conf | cut -f 1 | grep -E -v "(desktop|desktop-ts|desktopts)$"
echo -e "===============================================\n\n"


echo "==============================================="
echo Resources with .qm and .mo file name errors
echo "-----------------------------------------------"

#Listar los recursos sin incluir los que no tiene DIR_SYSTEM ni las lineas commentadas
for i in $( grep -E -v "^ *#|none" os_translations.conf | sed -e 's/  *//g; s/\t\t*/;/g'); do
	#statements
	RESOURCE=$(echo $i | cut -d ";" -f 1)
	DIR_SYSTEM=$(echo $i | cut -d ";" -f 2)
	APP_NAME=$(echo $i | cut -d ";" -f 3)

	TRANSLATIONS_FILES=$(ls $DIR_SYSTEM$APP_NAME* 2> /dev/null)

	#echo $APP_NAME

	if [[ $APP_NAME ]]; then
		#statements
		if [[ -z $TRANSLATIONS_FILES ]]; then
			#statements
			#echo -e $APP_NAME"... ERROR"
			FIX_APP_NAME=$(echo $i | cut -d ";" -f 4)

			if [[ $FIX_APP_NAME ]]; then
				
				#echo FIX_APP_NAME ENCONTRADO... $FIX_APP_NAME
				TRANSLATIONS_FILES=$(ls $DIR_SYSTEM$FIX_APP_NAME* 2> /dev/null)

				if [[ -z $TRANSLATIONS_FILES ]]; then
					
					echo -e "Resource: $RESOURCE\nFIX_APP_NAME $FIX_APP_NAME not found in $DIR_SYSTEM\n"
				fi

			else
				echo -e "Resource: $RESOURCE\nAPP_NAME $APP_NAME not found in $DIR_SYSTEM\n"
				#echo "NO HAY FIX_APP_NAME"
			fi
		else
			echo -e $RESOURCE"... OK" > /dev/null
		fi
	else
		echo -e "Resource: $RESOURCE\nAPP_NAME not found in os_translations.conf\n"
	fi

	

	#echo -e "$APP_NAME → Resource: $(echo $i | cut -d ";" -f 1)\n $APP_NAME not found in $DIR_SYSTEM\n"


done

echo -e "===============================================\n\n"




echo "==============================================="
echo Resources app name errors
echo "-----------------------------------------------"

#Listar los recursos sin incluir los que no tiene DIR_SYSTEM ni las lineas commentadas
for i in $( grep -E -v "^ *#|none" os_translations.conf | sed -e 's/  *//g; s/\t\t*/;/g'); do
	#statements
	RESOURCE=$(echo $i | cut -d ";" -f 1)
	DIR_SYSTEM=$(echo $i | cut -d ";" -f 2)
	APP_NAME=$(echo $i | cut -d ";" -f 3)

	NAME_VERIFICATION=$(echo $i | cut -d ";" -f 1 | cut -d "." -f 2)

	
	if [[ $NAME_VERIFICATION != $APP_NAME ]]; then
		#statements
		echo -e "Resource: $RESOURCE - APP_NAME does not match the RESOURCE name"
		echo -e "APP_NAME: "$(echo $i | cut -d ";" -f 1 | cut -d "." -f 1 | sed 's/./-/g').$APP_NAME"\n"
	fi
	

	
	
done

echo -e "==============================================="
