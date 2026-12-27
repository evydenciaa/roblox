"""Ferramentas locais do jogo. Requer apenas Python 3.10+ e a biblioteca padrão."""
import argparse
from collections import Counter
import concurrent.futures
import hashlib
import io
import json
import os
from pathlib import Path
import platform
import re
import subprocess
import sys
import tempfile
import urllib.request
import xml.etree.ElementTree as ET
import zipfile

ROOT = Path(__file__).resolve().parent
CACHE = ROOT / ".cache"
LOCK = json.loads((ROOT / "tools.lock.json").read_text(encoding="utf-8"))
PLACE = Path("build/Linha13.rbxlx")


def write_atomic(path, data, executable=False):
    path.parent.mkdir(parents=True, exist_ok=True)
    with tempfile.NamedTemporaryFile(dir=path.parent, delete=False) as tmp:
        tmp.write(data)
    staged = Path(tmp.name)
    try:
        if executable:
            staged.chmod(0o755)
        staged.replace(path)
    finally:
        staged.unlink(missing_ok=True)


def fetch(url, digest):
    """Cache local verificado em toda leitura. Nenhuma instalação global."""
    path = CACHE / digest / url.rsplit("/", 1)[-1]
    if path.is_file():
        data = path.read_bytes()
    else:
        print("Baixando", path.name, flush=True)
        with urllib.request.urlopen(url, timeout=120) as response:
            data = response.read()
    if hashlib.sha256(data).hexdigest() != digest:
        raise ValueError(f"SHA-256 incorreto em {path.name}. Confira tools.lock.json e remova {path}.")
    if not path.exists():
        write_atomic(path, data)
    return path, data


def tool(name):
    item = LOCK[name]
    if name == "types":
        return fetch(item["url"], item["sha256"])[0]
    system = sys.platform
    arch = platform.machine().lower()
    if system == "darwin" and arch == "arm64":
        system = "darwin-arm64" if name == "rojo" else "darwin"
    elif arch not in ("amd64", "x86_64") or system not in item["assets"]:
        raise ValueError(f"Plataforma sem binários fixados: {system} {arch}")
    archive, digest = item["assets"][system]
    path, data = fetch(item["url"] + archive, digest)
    filename = name + (".exe" if os.name == "nt" else "")
    with zipfile.ZipFile(io.BytesIO(data)) as package:
        binary = package.read(filename)
    exe = path.with_name(filename)
    if not exe.is_file() or exe.read_bytes() != binary:
        write_atomic(exe, binary, executable=True)
    return exe


def run(program, *args):
    print(">", program.name, *args, flush=True)
    subprocess.run([program, *args], check=True)


def new_module(name):
    if not name or not re.fullmatch(r"[A-Z][A-Za-z0-9]{0,48}", name):
        raise ValueError("Use um nome PascalCase, por exemplo, python dev.py new Lanterna")
    code = Path(f"src/server/{name}.luau")
    spec = Path(f"tests/{name}.spec.luau")
    if code.exists() or spec.exists():
        raise ValueError("O módulo ou o teste já existe. Nenhum arquivo foi substituído.")
    for path in (code, spec):
        path.parent.mkdir(parents=True, exist_ok=True)
    with code.open("x", encoding="utf-8") as file:
        file.write(f"--!strict\nlocal {name} = {{}}\n\nreturn table.freeze({name})\n")
    with spec.open("x", encoding="utf-8") as file:
        file.write(f'--!strict\nlocal {name} = require("../src/server/{name}")\n'
                   f'assert(table.isfrozen({name}))\nerror("Escreva o teste de comportamento de {name}")\n')
    print(code, spec, "criados. Substitua o erro intencional pelo teste de comportamento.")


def build(rojo):
    """Verifique se cada script de src entrou exatamente uma vez com a classe correta."""
    expected = Counter()
    for file in Path("src").rglob("*.luau"):
        kind = "ModuleScript"
        if file.name.endswith(".server.luau"):
            kind = "Script"
        elif file.name.endswith(".client.luau"):
            kind = "LocalScript"
        expected[(kind, file.read_text(encoding="utf-8"))] += 1
    PLACE.parent.mkdir(exist_ok=True)
    with tempfile.TemporaryDirectory(dir=PLACE.parent) as staging:
        candidate = Path(staging) / PLACE.name
        run(rojo, "build", "-o", candidate)
        actual = Counter()
        for item in ET.parse(candidate).iter("Item"):
            source = item.find('Properties/*[@name="Source"]')
            if source is not None:
                actual[(item.get("class"), source.text or "")] += 1
        if not expected or expected != actual:
            raise ValueError("Scripts ausentes, duplicados ou inesperados no place. Confira default.project.json.")
        candidate.replace(PLACE)
    print(f"OK: {PLACE} ({sum(actual.values())} scripts verificados)")


def main():
    os.chdir(ROOT)
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument("command", choices=["check", "test", "build", "serve", "plugin", "new"])
    parser.add_argument("name", nargs="?")
    args = parser.parse_args()
    if args.command == "new":
        return new_module(args.name)
    if args.name:
        parser.error("Só 'new' recebe um nome.")
    if args.command == "serve":
        return run(tool("rojo"), "serve", "--address", "127.0.0.1")
    if args.command == "plugin":
        return run(tool("rojo"), "plugin", "install")
    names = list(LOCK) if args.command == "check" else ["luau" if args.command == "test" else "rojo"]
    with concurrent.futures.ThreadPoolExecutor(max_workers=4) as workers:
        tools = dict(zip(names, workers.map(tool, names)))
    if "luau" in tools:
        tests = sorted(Path("tests").rglob("*.spec.luau"))
        if not tests:
            raise ValueError("Nenhum teste encontrado.")
        run(tools["luau"], *tests)
    if args.command == "check":
        for root in ("src", "tests"):
            for file in Path(root).rglob("*.luau"):
                if not file.read_text(encoding="utf-8").startswith("--!strict\n"):
                    raise ValueError(f"Falta --!strict em {file}")
        run(tools["rojo"], "sourcemap", "--include-non-scripts", "-o", "sourcemap.json")
        run(tools["luau-lsp"], "analyze", "--platform", "roblox", "--sourcemap", "sourcemap.json",
            "--definitions", "@roblox=" + str(tools["types"]), "src", "tests")
    if "rojo" in tools:
        build(tools["rojo"])


if __name__ == "__main__":
    try:
        main()
    except subprocess.CalledProcessError as error:
        sys.exit(error.returncode)
    except (OSError, ValueError, zipfile.BadZipFile) as error:
        sys.exit(str(error))
