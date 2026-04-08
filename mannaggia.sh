#!/usr/bin/env bash
############################################################
# Mannaggiatore automatico per VUA depressi
# idea originale by Alexiobash dallo script incazzatore.sh
# ampliata, riscritta e mantenuta da Pietro "Legolas" Suffritti
# convertita in mannaggia.sh rel 0.2
# Collaborators:
# Enrico "Henryx" Bianchi, Alessandro "Aleskandro" Di Stefano,
# Davide "kk0nrad" Corrado
# patcher e contributors:
# Marco Placidi, Maurizio "Tannoiser" Lemmo, Matteo Panella
# Mattia Munari
# thanks to : Veteran Unix Admins group on Facebook
# released under GNU-GPLv3
############################################################
# parametri da command line:
# --audio : attiva mplayer per fargli pronunciare i santi
# --spm <n> : numero di santi per minuto
# --wall : invia l'output a tutte le console : attenzione , se non siete root o sudoers disattivare il flag -n
# --nds <n> : numero di santi da invocare (di default continua all'infinito)
# --nds <n> : numero di santi da invocare (di default continua all'infinito)
# --shutdown : se nds > 0 e si e` root al termine delle invocazioni spegne
# --off  : se si e` root invoca un solo santo e spegne (equivale a --nds 1 --shutdown)
# --saintoftheday  :  variante che invoca biastime e improperi verso i santi del giorno
audioflag=false
saintofthedayflag=false
spm=1
spmflag=false
nds=-1
pot=-1
ndsflag=false
wallflag=false
shutdown=false
off=false
#DELSTRING1="</FONT>"
#DELSTRING2="</b>"
DEFPLAYER="mplayer -cache 1024 -"
PLAYER="${PLAYER:-$DEFPLAYER}"
LC_CTYPE=C

if [ $(uname) = "Darwin" ]
	then
	shufCmd=gshuf
	audiodev=coreaudio
	urand=$(LC_ALL=C tr -dc 'A-Z' < /dev/urandom | head -c 1)
	else
	shufCmd=shuf
	audiodev=alsa
	urand=$(</dev/urandom tr -dc A-Z|head -c1)
fi

say() {
	local IFS=+
	mplayer -ao $audiodev -really-quiet -noconsolecontrols "http://translate.google.com/translate_tts?ie=UTF-8&client=tw-ob&q=$*&tl=it"
}

# lettura parametri da riga comando
for parm in "$@"
	do
	# leggi dai parametri se c'e' l'audio
	if [ "$parm" = "--audio" ]
		then
		# non facciamo stronzate
		which "$(echo "$PLAYER" | awk '{print $1}')" >/dev/null 2>&1 || {
			echo "Ok, vuoi l'audio, ma il player dove sta?" >&2
			exit 255
		}
		audioflag=true
	fi

	# leggi dai parametri se c'e' da mandare i commenti su wall
	if [ "$parm" = "--wall" ]
		then
		wallflag=true
	fi

	# se spmflag
	# imposta i santi per minuto e resetta il flag
	if [ "$spmflag" = true ]
		then
		if [ "$parm" -lt 1 ]
			then
			spm=1
			spmflag=false
			else
			spm=$((60 / parm))
			spmflag=false
		fi
	fi

	# se parm = --spm
	# setta il flag spmflag
	if [ "$parm" = "--spm" ]
		then
		spmflag=true
	fi

	# se ndsflag
	# imposta il numero di santi da ciclare
	if [ "$ndsflag" = true ]
		then
		nds="$parm"
		ndsflag=false
	fi

	# se parm = --nds
	# setta il flag ndsflag
	if [ "$parm" = "--nds" ]
		then
		ndsflag=true
	fi

	# dipende da --nds
	if [ "$parm" = "--shutdown" ]
			then
			shutdown=true
	fi

	# imposta off su true, successivamente nds viene sovrascritto a 1
	if [ "$parm" = "--off" ]
			then 
			off=true
	fi
	# imposta saintofthedayflag su true per invocare la url apposita che raccoglie il subset di Santi del giorno
	if [ "$parm" = "--saintoftheday" ]
		        then
			saintofthedayflag=true
			nds=1
	fi

done

if [ $off = true ]
		then
		shutdown=true
		nds=1
fi
while [ "$nds" != 0 ]
	do
	# l'if condizionale per il parametro che permette di invocare i santi dalla pagina del giorno o della global
	if [ "$saintofthedayflag" = true ]
	then
		MANNAGGIA="Mannaggia $(curl -Ls "www.santiebeati.it/$(date +%m/%d)/"|grep -a tit|cut -d'>' -f 3-9|sed 's/<\/FONT> <FONT SIZE="-1"><b>/ /;s/<\/A>//g;s/<\/b>.*$//g;/^[[:space:]]*$/d'|$shufCmd -n1 |iconv -f ISO-8859-1)"
	else
	MANNAGGIA="Mannaggia $(curl -Ls "www.santiebeati.it/${urand}/"|grep -a tit|cut -d'>' -f 3-9|sed 's/<\/FONT> <FONT SIZE="-1"><b>/ /;s/<\/A>//g;s/<\/b>.*$//g;/^[[:space:]]*$/d'|$shufCmd -n1 |iconv -f ISO-8859-1)"
	fi
	
	if [ "$wallflag" = true ]
		then
		pot=$(( nds % 50 ))
		if [ "$pot" = 0 ]
			then
			echo "Systemd merda, Poettering vanaglorioso fonte di danni, ti strafulmini santa Cunegonda Bipalluta protrettice dei VUA"
			else
			# attenzione: se non siete root o sudoers dovete togliere dalla riga successiva "sudo" e "-n"
			echo "$MANNAGGIA" | sudo wall -n
		fi
		else
		echo "$MANNAGGIA" > /dev/stdout
	fi
	if [ "$audioflag" = true ]
		then
		say $MANNAGGIA 2>/dev/null
	fi

	sleep "$spm"
	nds=$((nds - 1))
done

if [ $shutdown = true -a $UID = 0 ]
		then
		halt
fi
