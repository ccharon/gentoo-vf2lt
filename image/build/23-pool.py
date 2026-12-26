#!/usr/bin/env python3
"""riscv64 container: build the resolved package list (/logs/queue.txt) with several emerge jobs.

Portage's own scheduler gets down to one job when the dependency graph has cycles. A package starts
here as soon as every dependency in DEPEND, BDEPEND, RDEPEND and IDEPEND is installed with the
right USE flags and no blocker matches. Whatever stays unresolved is left to the normal emerge run
that must follow (22-world.sh does that); it also verifies the whole result.
"""
import collections, os, subprocess, sys, time
import portage

JOBS = int(os.environ.get("POOL_JOBS", "6"))
KEYS = ("DEPEND", "BDEPEND", "RDEPEND", "IDEPEND")
trees = portage.db[portage.root]
port, var = trees["porttree"].dbapi, trees["vartree"].dbapi
conf = portage.config(clone=portage.settings)


def check(deps, use):
    """Return (missing atoms, matching blockers)."""
    missing, blocked = [], []
    for dep in deps:
        ok, atoms = portage.dep_check(dep, var, conf, myuse=use, myroot=portage.root, trees=portage.db)
        if not ok:
            return [str(atoms)], []
        for atom in map(str, atoms or ()):
            if not atom.startswith("!"):
                missing.append(atom)
            elif var.match(atom.lstrip("!")):
                blocked.append(atom)
    return missing, blocked


info = {}
for cpv in open("/logs/queue.txt").read().split():
    if var.cpv_exists(cpv):
        continue
    try:
        conf.setcpv(cpv, mydb=port)
        info[cpv] = (port.aux_get(cpv, KEYS), conf["PORTAGE_USE"].split())
    except KeyError:
        print("POOL skip, no such ebuild:", cpv, flush=True)

todo, running, failed, total = dict(info), {}, [], len(info)
while todo or running:
    for cpv, (proc, start) in list(running.items()):
        if proc.poll() is None:
            continue
        del running[cpv]
        good = proc.returncode == 0 and var.cpv_exists(cpv)
        if not good:
            failed.append(cpv)
        print(f"POOL {'done' if good else '>>> Failed'} {cpv} {time.time() - start:.0f}s | "
              f"{total - len(todo) - len(running) - len(failed)} of {total} complete, "
              f"{len(running)} running", flush=True)
    if len(running) < JOBS and todo:
        ready, wanted = [], collections.Counter()
        for cpv, (deps, use) in todo.items():
            missing, blocked = check(deps, use)
            wanted.update({portage.dep_getkey(a) for a in missing if a[0] in "<>=~" or "/" in a})
            if not missing and not blocked:
                ready.append(cpv)
        ready.sort(key=lambda c: -wanted[portage.cpv_getkey(c)])  # most wanted first
        for cpv in ready[: JOBS - len(running)]:
            del todo[cpv]
            log = open("/logs/pool/" + cpv.replace("/", "_") + ".log", "w")
            running[cpv] = (subprocess.Popen(
                [sys.executable, "/xpy/usr/bin/emerge", "--color", "n", "--nodeps", "--oneshot", "--jobs=1",
                 "--usepkg", "--binpkg-respect-use=y", "=" + cpv],
                stdout=log, stderr=subprocess.STDOUT, stdin=subprocess.DEVNULL), time.time())
            print("POOL start", cpv, flush=True)
        if not running:
            break
    time.sleep(2)
print(f"POOL-END left={len(todo)} failed={failed}", flush=True)
