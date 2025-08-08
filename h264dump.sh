#!/bin/bash
# deps: ffmepg, xxd, awk, grep
# usage: ./h264dump.sh video.mp4

TMP=`mktemp -d -p $PWD`
SIZES=$TMP/$(basename $1).sizes
ANNEXB_H264=$TMP/$(basename $1).h264

ffmpeg -i $1 -c:v copy -bsf h264_mp4toannexb $ANNEXB_H264 2> /dev/null
ffprobe -show_packets $ANNEXB_H264 2>/dev/null | grep "size=" > $SIZES
awk -F '=' -v f=$ANNEXB_H264 'BEGIN{offset=0; cnt=1} {cmd="xxd -s "offset " -l 128 -c 32 -g 1 -R never "f; print "\nPacket #"cnt ": size "$2; system(cmd); offset=offset+$2; cnt=cnt+1}' $SIZES

rm -rf $TMP
