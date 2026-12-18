#!/bin/bash

OLD1=test_data/old.png
NEW1=test_data/new.png
OLD2=test_data/olda.png
NEW2=test_data/newa.png
OLD3=test_data/oldb.png
NEW3=test_data/newb.png
# Opacity-only changes of black pixels
OLD4=test_data/oldc.png
NEW4=test_data/newc.png
REF1=test_data/reference_diff.png
REF2=test_data/reference_diffa.png
REF3=test_data/reference_diffb.png
REF4=test_data/reference_diffc.png

# ./pictdiff.py $OLD $NEW $REF
# ./pictdiff.py $OLD2 $NEW2 $REF2
# ./pictdiff.py $OLD3 $NEW3 $REF3
# ./pictdiff.py $OLD4 $NEW4 $REF4

REFMETRIC1=2089964
REFMETRIC2=11180000
REFMETRIC3=17711226
REFMETRIC4=321

npm install
go build pictdiff.go || exit 1
cargo build --release || exit 1

for flavor in "./pictdiff.py" "target/release/pictdiff" "./pictdiff" "node pictdiff.js"; do
	for sample in 1 2 3 4; do
		OLD="OLD$sample"
		NEW="NEW$sample"
		REF="REF$sample"
		REFMETRIC="REFMETRIC$sample"

		$flavor ${!OLD} ${!NEW} tmp.png || exit 1
		METRIC=$($flavor ${!OLD} ${!NEW} tmp.png)
		if [ "$METRIC" -ne "${!REFMETRIC}" ]; then
			echo "Command produced an unexpected diff metric"
			exit 1
		fi
	
		./pictdiff.py ${!REF} tmp.png tmp2.png || exit 1
		MAPMETRIC=$(./pictdiff.py ${!REF} tmp.png tmp2.png)
		if [ "$MAPMETRIC" -ne 0 ]; then
			echo "Command produced an unexpected diff map"
			exit 1
		fi
	done
done

rm tmp.png tmp2.png
