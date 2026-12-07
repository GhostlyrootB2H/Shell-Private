#!/bin/sh
exec > /tmp/probe_out.txt 2>&1
echo "=== probe run $(date) ==="
echo "--- seccomp in cron ctx ---"
grep -iE "Seccomp|NoNewPrivs" /proc/self/status
echo "--- unshare -U ---"
unshare -U id 2>&1
echo "--- unshare -Ur ---"
unshare -Ur id 2>&1
echo "--- unshare -Urm ---"
unshare -Urm id 2>&1
echo "--- unshare -U --mount-proc ---"
unshare -Umr id 2>&1
echo "--- clone newuser via python ---"
python3 - <<PYEOF 2>&1
import ctypes,os
libc=ctypes.CDLL("libc.so.6",use_errno=True)
CLONE_NEWUSER=0x10000000
r=libc.unshare(CLONE_NEWUSER)
print("unshare ret",r,"errno",ctypes.get_errno(), os.strerror(ctypes.get_errno()) if r else "")
if r==0:
    print("inside userns:", os.getuid(), os.geteuid())
PYEOF
echo "--- kernel detail ---"
uname -a
echo "--- overlay/userns sysctls ---"
sysctl -a 2>/dev/null | grep -iE "unprivileged_userns|max_user_namespaces|user.max" | head
echo "=== END ==="