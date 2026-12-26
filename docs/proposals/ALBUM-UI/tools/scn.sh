#!/bin/bash
# One opening-logo case: scn.sh NAME URL W H TIMES "ACTS" SHIMFLAGS PROFILE [fresh]
# Pictures go to $O/NAME-<ms>.png; the profile (and its localStorage) in /tmp/intro/p-PROFILE is kept between runs
# unless "fresh". ACTS are "ms:script" joined by ";;"; LOG in them prints the intro's state (spl_log.js).
# RM=1 in the environment reports Reduce Motion on. SHIMFLAGS: 1, or 1,__GESTURE (and __BLOCKALL, __FAIL, ...).
cd "$(dirname "$0")"; N=$1; U=$2; W=$3; H=$4; T=$5; A=$6; F=$7; P=$8; O=${O:-/tmp/intro/s}; mkdir -p "$O"
[ "$9" = fresh ] && rm -rf /tmp/intro/p-$P
L=$(tr '\n' ' ' < spl_log.js); A2=${A//LOG/$L}
RM=$RM XDG_DATA_HOME=/tmp/intro/p-$P/d XDG_CACHE_HOME=/tmp/intro/p-$P/c SHIM=$F ACTS="$A2" timeout 60 xvfb-run -a /usr/bin/python3.12 shot3.py "$U" $W $H "$O/$N" "$T" 2>&1 \
  | grep -a -E "SPL |VSHIM|JS ERROR|jsErr" | sed "s/^.*CONSOLE LOG //; s/^/[$N] /" | cut -c1-330
