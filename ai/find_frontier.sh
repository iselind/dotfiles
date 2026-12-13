#!/bin/sh

model="${1:-qwen3.5:9b}"

ollama_host=localhost
ollama_port=11434

# This script assumes that Ollama allocates all that is needed right from the start.

get_max() {
	model="$1"
	curl -s http://localhost:11434/api/show \
		-H 'Content-Type: application/json' \
		-d "{\"model\":\"$model\",\"verbose\":true}" |
		jq -r '.model_info | to_entries[] | select(.key | endswith(".context_length")) | .value' || exit 1
}

hi() {
	model="$1"
	ctx_len="$2"
	fits=0

	curl -s "http://$ollama_host:$ollama_port/api/generate" -d "{
		\"model\": \"$model\",
		\"prompt\": \"Hi\",
		\"stream\": false,
		\"keep_alive\": \"1m\",
		\"options\": {
			\"num_ctx\": $ctx_len
		}
	}" > /dev/null

	ollama ps | grep -q '100% GPU' && fits=0 || fits=1 # 0 == success
	ollama stop "$model"
	return $fits
}

call_hi() {
	model="$1"
	ctx_len="$2"
	if hi "$model" "$ctx_len"; then
		echo "$model@$ctx_len: fits"
		return 0
	else
		echo "$model@$ctx_len: doesn't fit"
		return 1
	fi
}

if [ $(ollama ps | wc -l) -gt 1 ]; then
	echo "Other models are already loaded."
	exit 1
fi

ctx=8192
ctx_lim=$((ctx/2))
ctx_max=$(get_max "$model")

# Try an early exit
# Testing max first
if call_hi "$model" "$ctx_max"; then
	echo "Model max ($ctx_max) fits!"
	exit 0
fi

best=$ctx
left=$ctx
right=$ctx_max

while [ $(( right-left )) -gt $ctx_lim ]; do
	candidate=$(( (left+right)/2 ))

	if call_hi "$model" "$candidate"; then
		# Fits
		left=$candidate
		best=$left
	else
		# Doesn't fit
		right=$candidate
	fi
done
echo "Best fit for model '$model' found: $best"
