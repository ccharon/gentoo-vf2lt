#!/usr/bin/env python3
"""vf2lt/boottest container: run the finished image in QEMU and drive it.

  70-vm.py start IMAGE [EXTRA_DISK]  start in the background, serial log in /vm/serial.log
  70-vm.py wait REGEX SECONDS        wait until the serial output contains REGEX
  70-vm.py send TEXT                 type a line on the serial console
  70-vm.py run COMMAND [SECONDS]     run a shell command on the serial console, print its output
  70-vm.py put FILE GUESTFILE         copy a small file into the guest
  70-vm.py click X Y                  left click (screen 1280x720)
  70-vm.py shot FILE.png             screenshot
  70-vm.py key KEY... | type TEXT    keyboard input for the graphical session (US layout)
  70-vm.py mon COMMAND               raw QEMU monitor command

The kernel is started directly: the UKI carries the device tree of the board, which does not fit the
QEMU machine. "aia" gives the machine MSI like the board has; with the legacy PCI interrupts the emulated
NVMe loses completions and the guest hangs for a minute at a time. The boot chain itself is covered by 40-boottest.sh.
"""
import base64, json, os, re, socket, subprocess, sys, time
V = "/vm"


def sock(name):
    s = socket.socket(socket.AF_UNIX)
    s.connect(f"{V}/{name}")
    return s


def monitor(cmd):
    s = sock("mon"); s.settimeout(3)

    def read():
        out = b""
        try:
            while not out.endswith(b"(qemu) "):
                part = s.recv(65536)
                if not part:  # QEMU has ended
                    break
                out += part
        except TimeoutError:
            pass
        return re.sub(r"\x1b\[[0-9;]*[A-Za-z]", "", out.decode(errors="replace"))
    read(); s.sendall(cmd.encode() + b"\n")
    return read()


def log(pos=0):
    with open(f"{V}/serial.log", "rb") as f:
        f.seek(pos)
        return f.read().decode(errors="replace")


def wait(rx, secs, pos=0):
    end = time.time() + secs
    while time.time() < end:
        m = re.search(rx, log(pos))
        if m:
            return m
        time.sleep(0.5)
    return None


def serial(text):
    s = sock("ser"); s.sendall(text.encode()); time.sleep(0.3); s.close()


SHIFT = dict(zip('!@#$%^&*()_+{}|:"<>?~', "1234567890-=[]\\;',./`"))
NAMES = {" ": "spc", "-": "minus", "=": "equal", "[": "bracket_left", "]": "bracket_right", "\\": "backslash",
         ";": "semicolon", "'": "apostrophe", ",": "comma", ".": "dot", "/": "slash", "`": "grave_accent", "\n": "ret"}


def typing(text):
    for c in text:
        shift = c in SHIFT or c.isupper()
        c = SHIFT.get(c, c.lower())
        monitor("sendkey " + ("shift-" if shift else "") + NAMES.get(c, c)); time.sleep(0.08)


cmd, args = sys.argv[1], sys.argv[2:]
if cmd == "start":
    os.makedirs(V, exist_ok=True)
    img = args[0]
    out = subprocess.run(["sgdisk", "-i", "3", img], capture_output=True, text=True, check=True).stdout
    off = int(re.search(r"First sector: (\d+)", out)[1]) * 512
    env = dict(os.environ, MTOOLS_SKIP_CHECK="1")
    subprocess.run(["mcopy", "-o", "-i", f"{img}@@{off}", "::vf2lt/Image", f"{V}/Image"], check=True, env=env)
    txt = subprocess.run(["mtype", "-i", f"{img}@@{off}", "::vf2lt.env"], capture_output=True, text=True, check=True, env=env).stdout
    append = re.search(r"^vf2lt_args=(.*)$", txt, re.M)[1]
    q = ["qemu-system-riscv64", "-M", "virt,aia=aplic-imsic", "-cpu", "rv64,sv48=off,sv57=off", "-accel", "tcg,thread=multi", "-smp", "8", "-m", "8G",
         "-kernel", f"{V}/Image", "-append", append, "-display", "none", "-no-reboot",
         "-drive", f"if=none,id=a,file={img},format=raw,cache=unsafe", "-device", "nvme,drive=a,serial=sd",
         "-device", "virtio-gpu-pci,xres=1280,yres=720", "-device", "qemu-xhci", "-device", "usb-kbd", "-device", "usb-tablet",
         "-netdev", "user,id=n", "-device", "virtio-net-pci,netdev=n,romfile=", "-device", "virtio-rng-pci",
         "-chardev", f"socket,id=s,path={V}/ser,server=on,wait=off,logfile={V}/serial.log", "-serial", "chardev:s",
         "-qmp", f"unix:{V}/qmp,server=on,wait=off", "-monitor", f"unix:{V}/mon,server=on,wait=off"]
    if len(args) > 1:
        q += ["-drive", f"if=none,id=b,file={args[1]},format=raw,cache=unsafe", "-device", "nvme,drive=b,serial=ssd"]
    p = subprocess.Popen(q, stdout=open(f"{V}/qemu.log", "w"), stderr=subprocess.STDOUT, start_new_session=True)
    time.sleep(2)
    dead = p.poll() is not None
    print("args:", append, "\n" + (open(f"{V}/qemu.log").read() if dead else "running")); sys.exit(dead)
elif cmd == "wait":
    m = wait(args[0], float(args[1])); print(m[0] if m else "TIMEOUT"); sys.exit(not m)
elif cmd == "send":
    serial(args[0] + "\r")
elif cmd == "run":
    tag = f"E{int(time.time())}"; pos = os.path.getsize(f"{V}/serial.log")
    serial(f"{args[0]}; echo {tag[:1]}''{tag[1:]}=$?\r")
    m = wait(tag + r"=(\d+)", float(args[1]) if len(args) > 1 else 50, pos)
    print(re.sub(r"\x1b[\[\]][0-9;?=]*[A-Za-z\\]?", "", log(pos)).replace("\r", "")); sys.exit(int(m[1]) if m else 124)
elif cmd == "put":
    data = base64.b64encode(open(args[0], "rb").read()).decode()
    serial(f": > /tmp/.put\r")
    for i in range(0, len(data), 200):
        serial(f"echo {data[i:i+200]} >> /tmp/.put\r")
    serial(f"base64 -d /tmp/.put > {args[1]}; chmod 755 {args[1]}\r")
elif cmd == "click":
    s = sock("qmp"); f = s.makefile("rw")

    def qmp(name, **a):
        f.write(json.dumps({"execute": name, "arguments": a}) + "\n"); f.flush()
        while "return" not in (r := json.loads(f.readline())):
            if "error" in r:
                sys.exit(str(r))
    qmp("qmp_capabilities")
    pos = [{"type": "abs", "data": {"axis": a, "value": int(v) * 32767 // m}} for a, v, m in (("x", args[0], 1280), ("y", args[1], 720))]
    qmp("input-send-event", events=pos); time.sleep(0.3)
    for down in (True, False):
        qmp("input-send-event", events=[{"type": "btn", "data": {"button": "left", "down": down}}]); time.sleep(0.1)
elif cmd == "shot":
    print(monitor(f"screendump {args[0]} -f png"))
elif cmd == "key":
    for k in args:
        monitor("sendkey " + k); time.sleep(0.2)
elif cmd == "type":
    typing(args[0])
elif cmd == "mon":
    print(monitor(" ".join(args)))
