### generate_results_previous.sh
## Download previous XLSX and process (same as generate_results but using responses_previous.html for the date/form link)
## Created Toby 26/10/2025


# Project Env
. $(dirname $0)/env.sh
set +x

# Check we have dates
if [ -z "$PrevDate" ]; then
	cd bin
	. generate_compdates.sh
fi

# Get previous sheet id
URL=$(grep URL= docs/responses_previous.html | sed 's/.*URL=\(.*\)".*/\1/' | sed 's:/view:/export\?format=xlsx:')

if [ -z "$URL" ]; then
	echo Failed to get the previous Sheet URL from docs/responses_previous.html
	exit 1
fi	


# There can be errors in the XLSX that need to be manually fixed, so we loop and allow [R]eload until it's all good
Reload=true
while $Reload == "true"; do 
	cd $PROJ_DIR/data/$PrevDate
	rm -f *.xlsx

	# Get the XLSX
	echo
	echo -n Getting responses XLSX...
	wget -q --content-disposition $URL
	echo Done

	# Run convert_spreadsheet scripts to extract results into CSVs for Python
	echo Processing results
	echo
	cd $PROJ_DIR

	cd bin
	. ./convert_spreadsheets.sh
	set +x
	echo
	echo
	echo "Are there any ERRORS above that need to be fixed in the XLSX? If so edit it in Google Drive and enter 'R' to reload the spreadsheet before continuing."
	echo 
	read -p "Enter R to [R]eload any manual changes to the XLSX, or [Enter] to continue processing when there are no issues: " UserSel

	case "$UserSel" in
		"R"|"r") Reload=true;;
		*) Reload=false;;
	esac
done


## Generate/updated the results pages with weekly_results.sh
echo
cd bin
. ./weekly_results.sh


## Commit and continue
read -p "Take note of the prizewinners/PBs above and enter 'Y' to commit changes to git (anything else will skip the commit): " DoCommit

if [ "$DoCommit" == "Y" ]; then
	echo
	echo "Committing changes, please wait..."
	echo
	git add . 
	git commit -m "Results for $PrevDate"
fi

