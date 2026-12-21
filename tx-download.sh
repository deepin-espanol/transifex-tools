#!/bin/bash

#-This is a bash script for use with transifex


#-==============================================================================
#-                            tx-download.sh
#-
#-  Author  : Isaías Gatjens M - Twitter @igatjens
#-  Version : v0.2
#-  License : Distributed under the terms of GNU GPL version 2 or later
#-
#-
#-  notes   : 
#-==============================================================================

#Puede consultar los códigos de idioma en https://www.transifex.com/explore/languages/.
#You can check the language codes at https://www.transifex.com/explore/languages/.

LANGUAGE=es

echo -e "
-------------------------------------
The current language code is \"$LANGUAGE\".
-------------------------------------

You can check the language codes at https://www.transifex.com/explore/languages/.

E) EXIT 
C) Change language code

ENTER to continue."

EXIT=0
read EXIT

if [[ "$EXIT" == "e"  ]] || [[ "$EXIT" == "E"  ]]; then
	#statements
	exit 0
elif [[ "$EXIT" == "c"  ]] || [[ "$EXIT" == "C"  ]]; then
	#statements
	echo -e "\nEnter the language code"
	read LANGUAGE

	sed -i "s|^LANGUAGE=.*$|LANGUAGE=$LANGUAGE|" tx-download.sh

	echo -e "\nThe new language code is \"$LANGUAGE\".\n"
	echo "Press ENTER to continue."
	read EXIT
fi


#Hacer una lista de los recursos - #Make a list of resources
RESOURCES_LIST=$( cat .tx/config | grep file_filter | sed -e "s|file_filter            = translations/||g" -e "s|/.*$||g" )

RESOURCES_QUANTITY=$( echo $RESOURCES_LIST | wc -w )


echo ""
echo "Configured resources"
echo "---------------------------------------"
echo $RESOURCES_LIST | sed "s| |\n|g"
echo ""
echo "Total resources: "$RESOURCES_QUANTITY
echo "======================================="
echo ""
echo -e "Do you want to download them?
---------------------------------------
I) Download only the resources that are installed (they have a DIR_SYSTEM in os_translations.conf).
N) Do not download and exit.

ENTER to download all of them."

EXIT=0
read EXIT

if [[ "$EXIT" == "n"  ]] || [[ "$EXIT" == "N"  ]]; then
	#statements
	exit 0
elif [[ "$EXIT" == "i"  ]] || [[ "$EXIT" == "I"  ]]; then
	#Solo los recursos con destino en os_translations.conf - Only resources with a destination in os_translations.conf
	INSTALLABLE=$(grep -E -v "^ *#|none" os_translations.conf | cut -f 1 | sed 's/ //g' | grep . | sort -u)
	RESOURCES_LIST=$(comm -12 <(echo "$RESOURCES_LIST" | sed "s| |\n|g" | sort -u) <(echo "$INSTALLABLE"))
	RESOURCES_QUANTITY=$( echo $RESOURCES_LIST | wc -w )
	echo -e "\nInstallable resources: $RESOURCES_QUANTITY\n"
fi

#Descargar cada recurso - #Download each resource
COUNTER=1
for i in $RESOURCES_LIST; do

	echo ""
	echo "======================================="
	echo "Downloading resource "$COUNTER de $RESOURCES_QUANTITY"..."
	echo "Project: "$( echo $i | cut -d "." -f 1)
	echo "Resource: "$( echo $i | sed "s|^.*\.||")
	
	#Descargar recurso - #Download resource
	tx pull -s -l $LANGUAGE -r $i -t

    echo "======================================="

	let COUNTER=COUNTER+1

done
