"""Audit de securite Oracle : execute les controles SEC-xx en lecture seule."""
import argparse
import csv
import datetime
import json
import os
import re
import subprocess
import time

import oracledb

RACINE = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
CONTENEUR = "oracle-bank"
PORT_ATTENDU = "1521"


def lire_env(chemin):
    cfg = {}
    with open(chemin, encoding="utf-8-sig") as f:
        for ligne in f:
            ligne = ligne.strip()
            if not ligne or ligne.startswith("#") or "=" not in ligne:
                continue
            cle, valeur = ligne.split("=", 1)
            cfg[cle.strip()] = valeur.strip().strip('"').strip("'")
    return cfg


def maintenant():
    return datetime.datetime.now().astimezone().isoformat(timespec="seconds")


def lancer(commande):
    try:
        r = subprocess.run(commande, capture_output=True, text=True, encoding="utf-8", errors="replace", timeout=60)
        return (r.stdout or "") + (r.stderr or "")
    except (OSError, subprocess.SubprocessError) as e:
        return "ERREUR : " + str(e)


def lire_liaisons():
    sortie = lancer(["docker", "port", CONTENEUR])
    liaisons = []
    for ligne in sortie.splitlines():
        m = re.match(r"^\s*(\d+)/(\w+)\s*->\s*(.+):(\d+)\s*$", ligne)
        if m:
            liaisons.append({"port": m.group(1), "proto": m.group(2), "adresse": m.group(3).strip("[]")})
    return sortie, liaisons


def controle_listener():
    sortie_port, liaisons = lire_liaisons()
    sortie_ls = lancer(["docker", "exec", CONTENEUR, "lsnrctl", "status"])
    lignes = []
    if not liaisons:
        lignes.append({"finding": "docker port", "detail": "aucune liaison de port lisible (conteneur arrete ?)"})
    for l in liaisons:
        if l["adresse"] not in ("127.0.0.1", "::1"):
            lignes.append({"finding": l["port"] + "/" + l["proto"], "detail": "publie sur " + l["adresse"] + " (attendu 127.0.0.1)"})
    ports = re.findall(r"\(PROTOCOL=tcp\)\(HOST=[^)]*\)\(PORT=(\d+)\)", sortie_ls, re.I)
    if not ports:
        lignes.append({"finding": "lsnrctl", "detail": "aucun point d'ecoute TCP lisible"})
    for p in ports:
        if p != PORT_ATTENDU:
            lignes.append({"finding": "port " + p, "detail": "l'ecouteur ecoute sur un port inattendu"})
    texte = "docker port " + CONTENEUR + "\n" + sortie_port + "\ndocker exec " + CONTENEUR + " lsnrctl status\n" + sortie_ls
    return lignes, texte


def controle_ports_publies():
    sortie_port, liaisons = lire_liaisons()
    lignes = []
    if not liaisons:
        lignes.append({"finding": "docker port", "detail": "aucune liaison de port lisible (conteneur arrete ?)"})
    for l in liaisons:
        if l["port"] != PORT_ATTENDU or l["proto"] != "tcp":
            lignes.append({"finding": l["port"] + "/" + l["proto"], "detail": "port non necessaire publie sur " + l["adresse"]})
    texte = "docker port " + CONTENEUR + "\n" + sortie_port
    return lignes, texte


def evaluer(controle, lignes):
    autorises = controle.get("allowed", {})
    justifiables = controle.get("justifiable", {})
    restantes = [l for l in lignes if l["finding"] not in autorises]
    a_justifier = [l for l in restantes if l["finding"] in justifiables]
    violations = [l for l in restantes if l["finding"] not in justifiables]
    if violations:
        statut = "NON_CONFORME"
    elif a_justifier:
        statut = "A_JUSTIFIER"
    else:
        statut = "CONFORME"
    return statut, violations, a_justifier


def main():
    parser = argparse.ArgumentParser(description="Audit Oracle SEC-01 a SEC-18")
    parser.add_argument("--out", default=os.path.join(RACINE, "results", "before"))
    parser.add_argument("--only", nargs="*", help="limiter a certains identifiants")
    args = parser.parse_args()

    cfg = lire_env(os.path.join(RACINE, ".env"))
    sortie = os.path.abspath(args.out)
    dossier_preuves = os.path.join(sortie, "evidence")
    os.makedirs(dossier_preuves, exist_ok=True)
    with open(os.path.join(RACINE, "audit", "controls.json"), encoding="utf-8-sig") as f:
        controles = json.load(f)
    if args.only:
        controles = [c for c in controles if c["id"] in args.only]

    journal = []

    def log(message):
        ligne = "[" + maintenant() + "] " + message
        journal.append(ligne)
        print(ligne)

    debut = maintenant()
    connexion = oracledb.connect(user=cfg["DB_USER"], password=cfg["DB_PASSWORD"], dsn=cfg["DB_DSN"])
    curseur = connexion.cursor()
    curseur.execute("SELECT SYS_CONTEXT('USERENV','CON_NAME'), SYS_CONTEXT('USERENV','SESSION_USER') FROM dual")
    pdb, utilisateur = curseur.fetchone()
    log("Connexion : utilisateur " + utilisateur + ", base " + pdb + ", Oracle " + connexion.version)

    resultats = []
    for c in controles:
        type_c = c.get("type", "sql")
        t0 = time.perf_counter()
        if type_c == "listener_exposure":
            lignes, requete = controle_listener()
            source = "commande systeme (docker port, lsnrctl status)"
        elif type_c == "published_ports":
            lignes, requete = controle_ports_publies()
            source = "commande systeme (docker port)"
        else:
            source = "audit/sql/" + c["sql"]
            with open(os.path.join(RACINE, "audit", "sql", c["sql"]), encoding="utf-8-sig") as f:
                requete = f.read().strip().rstrip(";")
            curseur.execute(requete)
            lignes = []
            for r in curseur.fetchall():
                lignes.append({
                    "finding": "" if r[0] is None else str(r[0]),
                    "detail": "" if len(r) < 2 or r[1] is None else str(r[1]),
                })
        duree = round((time.perf_counter() - t0) * 1000)
        statut, violations, a_justifier = evaluer(c, lignes)
        log(c["id"] + " " + statut + " (" + str(len(violations)) + " infraction(s), " + str(duree) + " ms)")

        autorises = c.get("allowed", {})
        justifiables = c.get("justifiable", {})
        texte = [
            "Controle : " + c["id"] + " - " + c["title"],
            "Valeur attendue : " + c["expected"],
            "Date : " + maintenant(),
            "Source : " + source,
            "Requete ou commande :",
            requete,
            "",
            "Lignes renvoyees : " + str(len(lignes)),
        ]
        for l in lignes:
            if l["finding"] in autorises:
                marque = "autorise : " + autorises[l["finding"]]
            elif l["finding"] in justifiables:
                marque = "a justifier : " + justifiables[l["finding"]]
            else:
                marque = "INFRACTION"
            texte.append("  " + l["finding"] + " | " + l["detail"] + "  [" + marque + "]")
        texte.append("Statut : " + statut)
        with open(os.path.join(dossier_preuves, c["id"] + ".txt"), "w", encoding="utf-8", newline="\n") as f:
            f.write("\n".join(texte) + "\n")

        resultats.append({
            "id": c["id"],
            "category": c["category"],
            "title": c["title"],
            "expected": c["expected"],
            "status": statut,
            "violations": violations,
            "to_justify": a_justifier,
            "query_file": source,
            "evidence_file": "evidence/" + c["id"] + ".txt",
            "duration_ms": duree,
        })

    n = len(resultats)
    conformes = sum(1 for r in resultats if r["status"] == "CONFORME")
    a_justif = sum(1 for r in resultats if r["status"] == "A_JUSTIFIER")
    non_conformes = sum(1 for r in resultats if r["status"] == "NON_CONFORME")
    exceptions = sum(len(r["to_justify"]) for r in resultats)
    taux = round(100.0 * conformes / n, 1) if n else 0.0
    meta = {
        "started_at": debut,
        "finished_at": maintenant(),
        "database": connexion.version,
        "container": pdb,
        "audit_user": utilisateur,
        "controls_evaluated": n,
        "compliant": conformes,
        "to_justify": a_justif,
        "non_compliant": non_conformes,
        "exceptions_to_justify": exceptions,
        "compliance_rate_percent": taux,
    }
    with open(os.path.join(sortie, "controls.json"), "w", encoding="utf-8", newline="\n") as f:
        json.dump({"meta": meta, "controls": resultats}, f, ensure_ascii=False, indent=2)
        f.write("\n")
    with open(os.path.join(sortie, "controls.csv"), "w", encoding="utf-8-sig", newline="") as f:
        w = csv.writer(f)
        w.writerow(["id", "category", "title", "status", "violations", "to_justify", "expected", "findings"])
        for r in resultats:
            trouvailles = "; ".join(l["finding"] + " (" + l["detail"] + ")" for l in r["violations"] + r["to_justify"])
            w.writerow([r["id"], r["category"], r["title"], r["status"], len(r["violations"]), len(r["to_justify"]), r["expected"], trouvailles])

    log("Resume : " + str(conformes) + " conformes, " + str(a_justif) + " a justifier, " + str(non_conformes) + " non conformes sur " + str(n) + " (taux " + str(taux) + " %), " + str(exceptions) + " exception(s) a justifier")
    with open(os.path.join(sortie, "full_audit.log"), "w", encoding="utf-8", newline="\n") as f:
        f.write("\n".join(journal) + "\n")
    connexion.close()

    print()
    for r in resultats:
        print(r["id"].ljust(8) + r["category"].ljust(18) + r["status"].ljust(14) + r["title"])
    print()
    print("Resultats ecrits dans : " + sortie)


if __name__ == "__main__":
    main()
