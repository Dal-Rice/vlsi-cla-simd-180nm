#!/bin/bash
# drc, flat extraction and lvs of simd_top_v2 and simd_base_v2 against ../ngspice/simd_*.cir
# cells, tech file and tools come from ../../part1_cla4/magic; results in drc_lvs_results.txt, netlists in ext/
set -e
cd "$(dirname "$0")"
P1=../../part1_cla4
TECH=$P1/magic/SCN6M_DEEP.09.tech27
TOOLS=$P1/magic
LOG=drc_lvs_results.txt
: > $LOG
mkdir -p ext

# drc + flat extraction of one cell; the top-level labels are copied onto the flat copy
drc_extract() {
  c=$1
  echo "== $c"
  awk '$1 == "rlabel" {print "box "$3" "$4" "$5" "$6" ; label "$NF" c "$2}' $c.mag > ext/relabel_$c.tcl
  cat > ext/drc_extract_$c.tcl <<EOF
load $c
select top cell
expand
drc check
drc catchup
puts "DRC $c: [drc list count total] errors"
flatten -nolabels ${c}_flat
load ${c}_flat
source ext/relabel_$c.tcl
save ext/${c}_flat
extract do local
extract all
quit -noprompt
EOF
  magic -dnull -noconsole -T $TECH ext/drc_extract_$c.tcl </dev/null 2>&1 | grep -E "^DRC|rror" | tee -a $LOG
  python3 $TOOLS/ext2sp.py ext ${c}_flat
  python3 $TOOLS/ext2sp.py ext ${c}_flat --pex
}

drc_extract simd_top_v2
python3 $TOOLS/lvs.py ext/simd_top_v2_flat.spice ../ngspice/simd_top.cir simd_top $P1/ngspice/cells.cir $P1/magic/ref ref | tee -a $LOG
drc_extract simd_base_v2
python3 $TOOLS/lvs.py ext/simd_base_v2_flat.spice ../ngspice/simd_base.cir simd_base $P1/ngspice/cells.cir $P1/magic/ref ref | tee -a $LOG
