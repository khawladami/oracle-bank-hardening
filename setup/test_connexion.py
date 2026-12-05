"""Test de connexion Oracle avec le compte d'audit (lecture seule)."""
import os
import sys
from pathlib import Path

import oracledb


def charger_env(chemin):
    """Lit un fichier .env simple (CLE=valeur) sans bibliotheque externe."""
    valeurs = {}
    if not Path(chemin).exists():
        return valeurs
    for ligne in Path(chemin).read_text(encoding="utf-8").splitlines():
        ligne = ligne.strip()
        if not ligne or ligne.startswith("#") or "=" not in ligne:
            continue
        cle, valeur = ligne.split("=", 1)
        valeurs[cle.strip()] = valeur.strip()
    return valeurs


def main():
    racine = Path(__file__).resolve().parent.parent
    config = charger_env(racine / ".env")

    # Les variables d'environnement ont priorite sur le fichier .env
    utilisateur = os.environ.get("DB_USER", config.get("DB_USER"))
    mot_de_passe = os.environ.get("DB_PASSWORD", config.get("DB_PASSWORD"))
    dsn = os.environ.get("DB_DSN", config.get("DB_DSN"))

    if not (utilisateur and mot_de_passe and dsn):
        print("ERREUR : DB_USER, DB_PASSWORD ou DB_DSN manquant.")
        return 1

    try:
        with oracledb.connect(user=utilisateur, password=mot_de_passe, dsn=dsn) as connexion:
            with connexion.cursor() as curseur:
                curseur.execute(
                    "SELECT USER, SYS_CONTEXT('USERENV','CON_NAME') FROM dual"
                )
                compte, conteneur = curseur.fetchone()
                curseur.execute("SELECT COUNT(*) FROM dba_users")
                nb_comptes = curseur.fetchone()[0]
    except oracledb.Error as erreur:
        print(f"ERREUR de connexion : {erreur}")
        return 1

    print("Connexion reussie")
    print(f"  Compte    : {compte}")
    print(f"  Conteneur : {conteneur}")
    print(f"  Comptes   : {nb_comptes}")
    return 0


if __name__ == "__main__":
    sys.exit(main())
