"""Figures du modèle pour le rapport et la soutenance (membre 1).

Recharge les modèles enregistrés (model-1.0.0 = régression logistique, model-2.0.0 = Random Forest),
refait exactement le même découpage que train.py (seed 42, 20 % de test, stratifié) et produit :

  docs/captures/17-ml-courbe-roc.png          courbes ROC des deux modèles + référence naïve
  docs/captures/18-ml-matrice-confusion.png   matrice de confusion du modèle retenu (1.0.0, seuil 0,5)

Usage :
    python model/figures.py                       # télécharge le CSV si besoin (comme train.py)
    python model/figures.py --data Telco-Customer-Churn.csv
"""

from __future__ import annotations

import argparse
import json
from pathlib import Path

import joblib
import matplotlib

matplotlib.use("Agg")
import matplotlib.pyplot as plt
from sklearn.metrics import confusion_matrix, roc_auc_score, roc_curve
from sklearn.model_selection import train_test_split
from train import ARTIFACTS_DIR, download_dataset, load_dataset

OUT_DIR = Path(__file__).resolve().parent.parent / "docs" / "captures"

# Palette validée (catégorielle, mode clair) : bleu = modèle retenu, orange = modèle B
BLUE, ORANGE = "#257de0", "#f47230"
TEXT, TEXT_2, GRID, SURFACE = "#191919", "#666666", "#e7e7e7", "#ffffff"
SEQ = ["#cce3fd", "#9dc8f7", "#6aabf1", "#338ced", "#2370cd", "#1757ac", "#0e3d7e"]  # bleu clair -> foncé


def fr(x: float, d: int) -> str:
    """Nombre au format français (virgule décimale)."""
    return f"{x:.{d}f}".replace(".", ",")


def style(ax) -> None:
    ax.set_facecolor(SURFACE)
    for side in ("top", "right"):
        ax.spines[side].set_visible(False)
    for side in ("left", "bottom"):
        ax.spines[side].set_color(GRID)
    ax.tick_params(colors=TEXT_2, labelsize=10)
    ax.grid(color=GRID, linewidth=0.8)
    ax.set_axisbelow(True)


def roc_figure(models: dict, x_test, y_test, out: Path) -> dict:
    fig, ax = plt.subplots(figsize=(7.5, 6.2), dpi=150)
    fig.patch.set_facecolor(SURFACE)
    style(ax)
    aucs = {}
    for label, (model, color) in models.items():
        proba = model.predict_proba(x_test)[:, 1]
        fpr, tpr, _ = roc_curve(y_test, proba)
        aucs[label] = roc_auc_score(y_test, proba)
        ax.plot(fpr, tpr, color=color, linewidth=2, label=f"{label} — AUC {fr(aucs[label], 3)}")
    ax.plot([0, 1], [0, 1], color=TEXT_2, linewidth=1.2, linestyle=(0, (4, 4)), label="Référence naïve — AUC 0,500")
    ax.set_xlim(0, 1)
    ax.set_ylim(0, 1.01)
    ax.set_xlabel("Taux de faux positifs (clients fidèles signalés à tort)", color=TEXT, fontsize=11)
    ax.set_ylabel("Taux de vrais positifs (rappel : départs détectés)", color=TEXT, fontsize=11)
    ax.set_title(
        "Courbe ROC sur le jeu de test (1 409 clients)\nLes deux modèles sont presque à égalité",
        color=TEXT,
        fontsize=13,
        loc="left",
    )
    leg = ax.legend(loc="lower right", frameon=False, fontsize=10)
    for t in leg.get_texts():
        t.set_color(TEXT)
    fig.tight_layout()
    fig.savefig(out, facecolor=SURFACE)
    plt.close(fig)
    return aucs


def confusion_figure(model, x_test, y_test, out: Path) -> list[list[int]]:
    pred = (model.predict_proba(x_test)[:, 1] >= 0.5).astype(int)
    cm = confusion_matrix(y_test, pred)  # [[TN, FP], [FN, TP]]
    fig, ax = plt.subplots(figsize=(7.5, 6.2), dpi=150)
    fig.patch.set_facecolor(SURFACE)
    cmap = matplotlib.colors.LinearSegmentedColormap.from_list("bleu", SEQ)
    ax.imshow(cm, cmap=cmap, vmin=0, vmax=cm.max())
    names = [
        ["Vrais négatifs", "Faux positifs"],
        ["Faux négatifs\n(départs ratés)", "Vrais positifs\n(départs détectés)"],
    ]
    total = cm.sum()
    for i in range(2):
        for j in range(2):
            v = cm[i, j]
            ink = "#ffffff" if v > cm.max() * 0.45 else TEXT
            ax.text(j, i - 0.08, f"{v}", ha="center", va="center", fontsize=22, fontweight="bold", color=ink)
            ax.text(
                j,
                i + 0.2,
                f"{names[i][j]}\n{fr(100 * v / total, 1)} %",
                ha="center",
                va="center",
                fontsize=10,
                color=ink,
            )
    ax.set_xticks([0, 1], ["Prédit : reste", "Prédit : part"])
    ax.set_yticks([0, 1], ["Réel : reste", "Réel : part"])
    ax.tick_params(colors=TEXT, labelsize=11, length=0)
    for s in ax.spines.values():
        s.set_visible(False)
    # Fines séparations couleur du fond entre les cases
    for k in (0.5,):
        ax.axhline(k, color=SURFACE, linewidth=3)
        ax.axvline(k, color=SURFACE, linewidth=3)
    _tn, _fp, fn, tp = cm.ravel()
    ax.set_title(
        f"Matrice de confusion — modèle retenu 1.0.0\n(régression logistique, seuil 0,5)\n"
        f"Rappel {fr(100 * tp / (tp + fn), 1)} % : {tp} départs détectés sur {tp + fn}, {fn} ratés",
        color=TEXT,
        fontsize=12,
        loc="left",
    )
    fig.tight_layout()
    fig.savefig(out, facecolor=SURFACE)
    plt.close(fig)
    return cm.tolist()


def main() -> None:
    parser = argparse.ArgumentParser(description=__doc__, formatter_class=argparse.RawDescriptionHelpFormatter)
    parser.add_argument("--data", type=Path, default=None)
    parser.add_argument("--seed", type=int, default=42)
    parser.add_argument("--test-size", type=float, default=0.2)
    args = parser.parse_args()

    x, y, _ = load_dataset(args.data or download_dataset())
    _, x_test, _, y_test = train_test_split(x, y, test_size=args.test_size, stratify=y, random_state=args.seed)

    m1 = joblib.load(ARTIFACTS_DIR / "model-1.0.0.joblib")
    m2 = joblib.load(ARTIFACTS_DIR / "model-2.0.0.joblib")
    OUT_DIR.mkdir(parents=True, exist_ok=True)

    aucs = roc_figure(
        {
            "Modèle 1.0.0 — régression logistique (retenu)": (m1, BLUE),
            "Modèle 2.0.0 — Random Forest (bonus A/B)": (m2, ORANGE),
        },
        x_test,
        y_test,
        OUT_DIR / "17-ml-courbe-roc.png",
    )
    cm = confusion_figure(m1, x_test, y_test, OUT_DIR / "18-ml-matrice-confusion.png")

    # Contrôle : les chiffres doivent être ceux de metrics-1.0.0.json
    ref = json.loads((ARTIFACTS_DIR / "metrics-1.0.0.json").read_text(encoding="utf-8"))["metrics_test"]
    assert cm == ref["logreg"]["confusion_matrix [[TN, FP], [FN, TP]]"], (cm, ref["logreg"])
    print("AUC :", {k: round(v, 4) for k, v in aucs.items()})
    print("Matrice de confusion 1.0.0 :", cm, "(identique à metrics-1.0.0.json)")
    print("Figures écrites dans", OUT_DIR)


if __name__ == "__main__":
    main()
