#!/bin/sh
# Uruchamia lokalny aktualizator Nienudno. Ten sprawdza podpis wydania i pobrane pliki.
set -eu
stop() { printf '%s\n' "$1" >&2; exit 1; }
[ "$(uname -s)" = Linux ] || stop 'Ten plik jest dla Linuksa na laptopach Nienudno.'
[ "$(id -u)" != 0 ] || stop 'Uruchom jako zwykły użytkownik, bez sudo.'
root="$HOME/.local/share/NND/main"
tool="$root/linux/nno-update-state"
[ -x "$tool" ] && [ -d "$root/app" ] || stop 'Brakuje instalacji Nienudno na tym koncie. Sprawdź konto lub użyj instalatora USB Nienudno.'
if pgrep -u "$(id -u)" -x 'java|javaw|nno-launcher' >/dev/null; then
    stop 'Zapisz i zamknij Minecrafta oraz launcher. Potem ponów aktualizację.'
fi
printf '%s\n' 'Sprawdzam aktualizację Nienudno. Pobieranie i sprawdzanie plików może potrwać kilka minut.'
result=$("$tool" install-update --install "$root") || stop 'Aktualizacja nie powiodła się. Sprawdź internet i wolne miejsce. Jeśli błąd wróci, pokaż komunikat koordynatorowi.'
case "$result" in
    *'download already running'*) stop 'Trwa inne pobieranie. Poczekaj na jego zakończenie.' ;;
    *'blocked on this laptop'*) stop 'Wydanie zostało zablokowane na tym laptopie. Skontaktuj się z koordynatorem.' ;;
    *'waiting for classroom activation'*) stop 'Pobrano. W panelu prowadzącego sprawdź gotowość grupy i wybierz „Zwolnij dla klasy”.' ;;
esac
state=$("$tool" install-status --install "$root") || stop 'Nie udało się potwierdzić wersji. Sprawdź ustawienia launchera.'
active=$(printf '%s\n' "$state" | sed -n 's|^application: .*/releases/\([A-Za-z0-9._-]*\)$|\1|p')
target=$(printf '%s\n' "$result" | sed -nE 's/^(up to date|available|downloaded, waiting): ([A-Za-z0-9._-]+).*/\2/p' | tail -n 1)
[ -n "$active" ] && [ "$active" = "$target" ] || stop 'Nie potwierdzono zmiany wersji. Sprawdź „Zwolnij dla klasy” w panelu oraz numer w ustawieniach launchera.'
printf 'Aktywne wydanie: %s\nOtwórz Nienudno zwykłym skrótem.\n' "$active"
