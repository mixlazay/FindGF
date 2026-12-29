#!/bin/sh
# ต้องมี curl, jq และตั้งคีย์ก่อน: export ANTHROPIC_API_KEY=...
# อย่าให้คีย์ติดในคลิป และอย่าเขียนคีย์ลงในไฟล์
[ -z "$ANTHROPIC_API_KEY" ] && { echo "ยังไม่ได้ตั้ง ANTHROPIC_API_KEY"; exit 1; }

jq -n --rawfile me me.txt '{
  model: "claude-haiku-5-5",
  max_tokens: 1000,
  messages: [{role: "user", content:
    ("นี่คือสิ่งที่ผมชอบ:\n" + $me +
     "\nแนะนำสถานที่หรือกิจกรรม 3 อย่างที่น่าจะเจอคนชอบแบบเดียวกัน และเรื่องชวนคุยที่จริงใจอย่างละ 1 เรื่อง ตอบสั้น ๆ ไม่ต้องแชตแทนผม")}]
}' | curl -s https://api.anthropic.com/v1/messages \
  -H "x-api-key: $ANTHROPIC_API_KEY" \
  -H "anthropic-version: 2023-06-01" \
  -H "content-type: application/json" \
  -d @- | jq -r '(.content[]? | select(.type == "text") | .text), (.error.message? // empty)'
