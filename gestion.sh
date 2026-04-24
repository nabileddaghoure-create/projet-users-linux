#!/bin/bash

LOG="log.txt"

log_action() {
    echo "$(date) - $1" >> "$LOG"
}

user_exists() {
    id "$1" &>/dev/null
}

group_exists() {
    getent group "$1" &>/dev/null
}

user_in_group() {
    id -nG "$1" | grep -qw "$2"
}

while true
do

CHOIX=$(zenity --list \
--title="Gestion Linux" \
--width=450 --height=450 \
--column="Option" \
"Ajouter utilisateur" \
"Supprimer utilisateur" \
"Créer groupe" \
"Ajouter user à groupe" \
"Supprimer user d'un groupe" \
"Voir utilisateurs d'un groupe" \
"Lister utilisateurs" \
"Lister groupes" \
"Quitter")

case "$CHOIX" in

# ---------------- AJOUT USER ----------------
"Ajouter utilisateur")
USER=$(zenity --entry --title="Utilisateur" --text="Nom utilisateur :")
[ -z "$USER" ] && continue

if user_exists "$USER"; then
    zenity --error --text="Utilisateur existe déjà !"
else
    sudo useradd "$USER" && \
    zenity --info --text="Utilisateur ajouté : $USER" && \
    log_action "User ajouté : $USER"
fi
;;

# ---------------- SUPPRIMER USER ----------------
"Supprimer utilisateur")
USER=$(zenity --entry --title="Utilisateur" --text="Nom utilisateur :")
[ -z "$USER" ] && continue

if user_exists "$USER"; then
    sudo userdel "$USER" && \
    zenity --info --text="Utilisateur supprimé : $USER" && \
    log_action "User supprimé : $USER"
else
    zenity --error --text="Utilisateur inexistant"
fi
;;

# ---------------- CREER GROUPE ----------------
"Créer groupe")
GROUP=$(zenity --entry --title="Groupe" --text="Nom groupe :")
[ -z "$GROUP" ] && continue

if group_exists "$GROUP"; then
    zenity --error --text="Groupe existe déjà !"
else
    sudo groupadd "$GROUP" && \
    zenity --info --text="Groupe créé : $GROUP" && \
    log_action "Groupe créé : $GROUP"
fi
;;

# ---------------- AJOUT USER GROUPE ----------------
"Ajouter user à groupe")
USER=$(zenity --entry --title="Utilisateur" --text="Nom utilisateur :")
GROUP=$(zenity --entry --title="Groupe" --text="Nom groupe :")

[ -z "$USER" ] || [ -z "$GROUP" ] && continue

if ! user_exists "$USER"; then
    zenity --error --text="Utilisateur inexistant"
elif ! group_exists "$GROUP"; then
    zenity --error --text="Groupe inexistant"
elif user_in_group "$USER" "$GROUP"; then
    zenity --warning --text="Déjà dans ce groupe"
else
    sudo usermod -aG "$GROUP" "$USER" && \
    zenity --info --text="$USER ajouté à $GROUP" && \
    log_action "$USER ajouté à $GROUP"
fi
;;

# ---------------- SUPPRIMER USER GROUPE ----------------
"Supprimer user d'un groupe")
USER=$(zenity --entry --title="Utilisateur" --text="Nom utilisateur :")
GROUP=$(zenity --entry --title="Groupe" --text="Nom groupe :")

[ -z "$USER" ] || [ -z "$GROUP" ] && continue

if ! user_exists "$USER"; then
    zenity --error --text="Utilisateur inexistant"
elif ! group_exists "$GROUP"; then
    zenity --error --text="Groupe inexistant"
elif ! user_in_group "$USER" "$GROUP"; then
    zenity --warning --text="Utilisateur pas dans ce groupe"
else
    sudo gpasswd -d "$USER" "$GROUP" && \
    zenity --info --text="$USER retiré de $GROUP" && \
    log_action "$USER retiré de $GROUP"
fi
;;

# ---------------- USERS D'UN GROUPE ----------------
"Voir utilisateurs d'un groupe")
GROUP=$(zenity --entry --title="Groupe" --text="Nom du groupe :")
[ -z "$GROUP" ] && continue

if group_exists "$GROUP"; then
    USERS=$(getent group "$GROUP" | cut -d: -f4)
    [ -z "$USERS" ] && USERS="(aucun utilisateur)"

    echo "$USERS" > /tmp/group_users.txt

    zenity --text-info \
    --title="Membres de $GROUP" \
    --width=400 --height=300 \
    --filename="/tmp/group_users.txt"

    log_action "Affichage membres $GROUP"
else
    zenity --error --text="Groupe inexistant"
fi
;;

# ---------------- LISTE UTILISATEURS ----------------
"Lister utilisateurs")
cut -d: -f1 /etc/passwd | sort > /tmp/users.txt

zenity --text-info \
--title="Utilisateurs" \
--width=400 --height=500 \
--filename="/tmp/users.txt"

log_action "Liste users affichée"
;;

# ---------------- LISTE GROUPES ----------------
"Lister groupes")
cut -d: -f1 /etc/group | sort > /tmp/groups.txt

zenity --text-info \
--title="Groupes système" \
--width=400 --height=500 \
--filename="/tmp/groups.txt"

log_action "Liste groupes affichée"
;;

# ---------------- QUITTER ----------------
"Quitter")
log_action "Programme terminé"
exit
;;

esac

done
