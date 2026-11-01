#!/bin/bash

#-This is a bash script for use with transifex


#-==============================================================================
#-                            generate-translations.sh
#-
#-  Author  : Isaías Gatjens M - Twitter @igatjens
#-  Version : v0.2
#-  License : Distributed under the terms of GNU GPL version 2 or later
#-
#-
#-  notes   : 
#-==============================================================================

#Buscar un lrelease que funcione (Qt5 o Qt6) - #Find a working lrelease (Qt5 or Qt6)
#Se puede forzar uno con la variable LRELEASE - #You can force one with the LRELEASE variable
#  LRELEASE=/ruta/a/lrelease ./generate-translations.sh
#/usr/bin/lrelease suele ser qtchooser, que falla si no está Qt5, por eso se prueba ejecutándolo
#/usr/bin/lrelease is usually qtchooser, which fails without Qt5, so each candidate is test-run
QM_GENERATOR=""
for CANDIDATE in "$LRELEASE" /usr/lib/qt5/bin/lrelease /usr/lib/qt6/bin/lrelease lrelease6 lrelease-qt5 lrelease; do
	if [[ -n "$CANDIDATE" ]] && command -v "$CANDIDATE" > /dev/null 2>&1 \
		&& "$CANDIDATE" -version > /dev/null 2>&1; then
		QM_GENERATOR=$CANDIDATE
		break
	fi
done

if [[ -z "$QM_GENERATOR" ]]; then
	echo "The lrelease command is necessary to generate translations files."
	echo "Install lrelease with one of the following commands."
	echo "sudo apt install qt6-l10n-tools      (Qt6)"
	echo "sudo apt install qttools5-dev-tools  (Qt5)"

	exit 1
fi

echo "Using lrelease: $QM_GENERATOR"

#Comprobar si msgfmt está instalado - #Check if msgfmt are installed
if [[ -z $(which msgfmt) ]]; then
	#statements
	echo "The msgfmt command is necessary to generate translations files."
	echo "Install msgfmt with the following command."
	echo "sudo apt install gettext"

	exit 1
fi

DIR_TRANSLATIONS="translations"
APPLICACION_NAME=""

MO_GENERATOR=msgfmt

cd $DIR_TRANSLATIONS

for DIR_APPLICATION in $(ls -d */ | sed "s|/||g"); do
	
	

	#Obtener el nombre de la aplicación - Get applicarion name
	APPLICACION_NAME=$(echo $DIR_APPLICATION | cut -d "." -f 2)
	
	
	echo "======================================="
	echo $DIR_APPLICATION
	echo "======================================="
	#echo $APPLICACION_NAME
	#echo $DIR_TRANSLATIONS
	
	cd $DIR_APPLICATION
	
	ALL_FILES=$( ls -p | grep -v / ) 											#Obtenter solo los archivos 
	ST_FILES=$( echo $ALL_FILES | sed "s| |\n|g" | grep -E "\.[tT][sS]$" )		#Obtenter solo los archivos .ts
	PO_FILES=$( echo $ALL_FILES | sed "s| |\n|g" | grep -E "\.[pP][oO]$" )		#Obtenter solo los archivos .po

	echo "-------FILES-------"
	echo ".ts: "$ST_FILES
	echo -e ".po: "$PO_FILES"\n"

	

	#Generar los archivos .qm - Generate .qm files
	echo ".ts → .qm"
	for i in $ST_FILES; do
		#statements
		LANGUAJE_CODE=$( echo $i| cut -d "." -f 1)
		echo $APPLICACION_NAME"_"$LANGUAJE_CODE".qm"
		$QM_GENERATOR $i -qm $APPLICACION_NAME"_"$LANGUAJE_CODE".qm"
	done

	#Generar los archivos .mo - Generate .mo files
	echo -e "\n.po → .mo"
	for i in $PO_FILES; do
		#statements
		LANGUAJE_CODE=$( echo $i| cut -d "." -f 1)
		mkdir -p $LANGUAJE_CODE
		mkdir -p $LANGUAJE_CODE"/LC_MESSAGES"
		echo $LANGUAJE_CODE"/LC_MESSAGES/"$APPLICACION_NAME".mo"
		$MO_GENERATOR $i -o $LANGUAJE_CODE"/LC_MESSAGES/"$APPLICACION_NAME".mo"
	done

	echo "======================================="
	echo -e "\n\n"

	cd ..

done

cd ..