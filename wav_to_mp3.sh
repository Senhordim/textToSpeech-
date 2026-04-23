#!/bin/bash
# ============================================
# Conversor WAV → MP3
# Uso: ./wav_to_mp3.sh [opções] [arquivo(s) ou pasta]
# ============================================

# --- Configurações padrão ---
BITRATE="192k"
OUTPUT_DIR=""
KEEP_ORIGINAL=true
RECURSIVE=false

usage() {
    echo ""
    echo "Uso: $0 [opções] <arquivo.wav | pasta>"
    echo ""
    echo "Opções:"
    echo "  -b BITRATE    Bitrate do MP3 (padrão: 192k)"
    echo "                Exemplos: 128k, 192k, 256k, 320k"
    echo "  -o PASTA      Pasta de saída (padrão: mesma do arquivo)"
    echo "  -r            Busca recursiva em subpastas"
    echo "  -d            Apaga o arquivo WAV original após converter"
    echo "  -h            Exibe esta ajuda"
    echo ""
    echo "Exemplos:"
    echo "  $0 audio.wav"
    echo "  $0 -b 320k musica.wav"
    echo "  $0 -o /saida -r /pasta/com/wavs"
    echo "  $0 *.wav"
    echo ""
}

# --- Parse de argumentos ---
while getopts "b:o:rdh" opt; do
    case $opt in
        b) BITRATE="$OPTARG" ;;
        o) OUTPUT_DIR="$OPTARG" ;;
        r) RECURSIVE=true ;;
        d) KEEP_ORIGINAL=false ;;
        h) usage; exit 0 ;;
        *) usage; exit 1 ;;
    esac
done
shift $((OPTIND - 1))

if [ $# -eq 0 ]; then
    echo "❌ Erro: nenhum arquivo ou pasta informado."
    usage
    exit 1
fi

# Cria pasta de saída se necessário
if [ -n "$OUTPUT_DIR" ]; then
    mkdir -p "$OUTPUT_DIR"
fi

# --- Função de conversão ---
convert_file() {
    local input="$1"

    # Define o caminho de saída
    local basename
    basename=$(basename "${input%.wav}")

    if [ -n "$OUTPUT_DIR" ]; then
        local output="${OUTPUT_DIR}/${basename}.mp3"
    else
        local dir
        dir=$(dirname "$input")
        local output="${dir}/${basename}.mp3"
    fi

    echo "🔄 Convertendo: $input → $output"

    ffmpeg -i "$input" \
           -codec:a libmp3lame \
           -b:a "$BITRATE" \
           -y \
           "$output" \
           -loglevel error

    if [ $? -eq 0 ]; then
        echo "   ✅ Concluído: $output"
        if [ "$KEEP_ORIGINAL" = false ]; then
            rm "$input"
            echo "   🗑️  Original removido: $input"
        fi
    else
        echo "   ❌ Falhou: $input"
    fi
}

# --- Coleta arquivos ---
FILES=()

for arg in "$@"; do
    if [ -f "$arg" ]; then
        # Arquivo individual
        if [[ "$(echo "$arg" | tr '[:upper:]' '[:lower:]')" == *.wav ]]; then
            FILES+=("$arg")
        else
            echo "⚠️  Ignorado (não é WAV): $arg"
        fi
    elif [ -d "$arg" ]; then
        # Pasta
        if [ "$RECURSIVE" = true ]; then
            while IFS= read -r -d '' f; do
                FILES+=("$f")
            done < <(find "$arg" -iname "*.wav" -print0)
        else
            while IFS= read -r -d '' f; do
                FILES+=("$f")
            done < <(find "$arg" -maxdepth 1 -iname "*.wav" -print0)
        fi
    else
        echo "⚠️  Não encontrado: $arg"
    fi
done

# --- Executa conversões ---
TOTAL=${#FILES[@]}

if [ "$TOTAL" -eq 0 ]; then
    echo "❌ Nenhum arquivo WAV encontrado."
    exit 1
fi

echo ""
echo "🎵 Iniciando conversão de $TOTAL arquivo(s) — Bitrate: $BITRATE"
echo "────────────────────────────────────────"

SUCCESS=0
FAIL=0

for f in "${FILES[@]}"; do
    convert_file "$f"
    if [ $? -eq 0 ]; then
        ((SUCCESS++))
    else
        ((FAIL++))
    fi
done

echo "────────────────────────────────────────"
echo "✅ Convertidos: $SUCCESS | ❌ Falhas: $FAIL"
echo ""