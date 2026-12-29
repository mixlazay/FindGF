// FindGF.HC - จำลองโอกาสมีแฟนใน 26 สัปดาห์ ด้วย HolyC
// คอมไพเลอร์: holyc-lang  (hcc FindGF.HC แล้ว ./a.out)
// ตัวเลขใน Main() เป็นค่าสมมติ เปลี่ยนเป็นของตัวเองได้

#define TRIALS    100000
#define WEEKS     26
#define HALF_LIFE 7.0

class Plan
{
  I64 people;   // เจอคนใหม่กี่คนต่อสัปดาห์
  F64 reply;    // โอกาสตอบแชต
  F64 date;     // โอกาสยอมไปเดต
  F64 click;    // โอกาสคลิกกัน
  F64 wait;     // ดองแชตกี่วันก่อนชวน
};

U64 seed = 20261229;

F64 Rnd()       // สุ่มเลข 0 ถึง 1 (xorshift64)
{
  seed ^= seed << 13;
  seed ^= seed >> 7;
  seed ^= seed << 17;
  I64 n = seed & 0xFFFFFFFF;
  F64 r = n;
  return r / 4294967296.0;
}

// ความสนใจสลายตัวแบบครึ่งชีวิต
F64 Decay(F64 days)
{
  return exp(-0.69314718056 * days / HALF_LIFE);
}

Bool HalfYear(Plan *p, F64 alive)
{
  I64 w, i;
  for (w = 0; w < WEEKS; w++) {
    for (i = 0; i < p->people; i++) {
      if (Rnd() < p->reply) {
        if (Rnd() < alive * p->date) {
          if (Rnd() < p->click) return TRUE;
        }
      }
    }
  }
  return FALSE;
}

U0 Simulate(U8 *name, Plan *p)
{
  I64 i, win = 0;
  F64 alive = Decay(p->wait);
  for (i = 0; i < TRIALS; i++) {
    if (HalfYear(p, alive)) win++;
  }
  F64 pct = win;
  pct = pct * 100.0 / TRIALS;
  "%s : %.1f%%\n", name, pct;
}

U0 Main()
{
  Plan p;

  p.people = 10; p.reply = 0.10; p.date = 0.15;
  p.click = 0.05; p.wait = 3.0;
  Simulate("ทักมั่ว 10 คน/สัปดาห์", &p);

  p.people = 3; p.reply = 0.45; p.date = 0.30;
  p.click = 0.12; p.wait = 3.0;
  Simulate("ทักตรงกลุ่ม 3 คน/สัปดาห์", &p);

  p.wait = 14.0;
  Simulate("ตรงกลุ่ม แต่ดองแชต 14 วัน", &p);

  // ให้ Claude อ่าน me.txt แล้วแนะนำที่ไป + เรื่องที่ควรชวนคุย
  System("sh ./ask_claude.sh");
}

Main;
