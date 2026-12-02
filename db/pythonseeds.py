#!/usr/bin/env python

from __future__ import print_function

import sys
import os
import subprocess

#create folders if nonexistent
try:
    os.mkdir("/tmp")
except OSError:
    #The folder already exists.
    pass

userfile=open("/tmp/userdata.txt", "w")
profilefile=open("/tmp/profiledata.txt", "w")
friendfile=open("/tmp/frienddata.txt", "w")

#remove old files

date="2009-01-23 20:21:13"
usertext=""
profiletext=""
friendtext=""
seed_helper_path = os.path.dirname(os.path.abspath(__file__))+"/seed_helper.rb"
pw = subprocess.check_output(['ruby', seed_helper_path]).decode('ascii').strip()
if not pw:
    raise RuntimeError("The password hash helper returned no password digest.")
USERS=1000
FRIENDS_PER_USER=20
for i in range(1, USERS+1):
    usertext+=("%s\t"*5+"%s\n") % (str(i), "user"+str(i), pw,
                                            date, date, "member")
    profiletext+=("%s\t"*10+"%s\n") % (str(i), str(i), "21", "",
        "Insert description here.", date, date, "M", "user"+str(i), "0", "0")
    if i<USERS-(FRIENDS_PER_USER+10):
        for j in range(1, FRIENDS_PER_USER):
            if j==1:
                temp="0"
            else:
                temp="1"
            friendtext+=("%s\t"*7+"%s\n") % (str((i-1)*20+j), str(i), str(i+j),
                temp, date, date, str(i), str(i+j))
    userfile.write(usertext)
    profilefile.write(profiletext)
    friendfile.write(friendtext)
    usertext=""
    profiletext=""
    friendtext=""
userfile.close()
profilefile.close()
friendfile.close()
print("Generated development user, profile, and friend data.")
