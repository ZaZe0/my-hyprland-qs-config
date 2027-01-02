.pragma library

// the time in English words, always two lines

const ONES = ["zero", "one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten", "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen", "eighteen", "nineteen"];
const TENS = ["", "", "twenty", "thirty", "forty", "fifty"];

function number(n) {
    if (n < 20) return ONES[n];
    const rest = n % 10;
    return TENS[Math.floor(n / 10)] + (rest ? " " + ONES[rest] : "");
}

function minutes(n) {
    if (n === 15) return "quarter";
    if (n === 30) return "half";
    return n === 1 ? "one minute" : number(n);
}

// "nine / forty five"
function exact(h, m) {
    if (m === 0) return [number(h), "o'clock"];
    return [number(h), m < 10 ? "oh " + number(m) : number(m)];
}

// "quarter / to ten"
function talk(h, m) {
    const now = h % 12 || 12;
    const next = now % 12 + 1;
    if (m === 0) return [number(now), "o'clock"];
    if (m <= 30) return [minutes(m), "past " + number(now)];
    return [minutes(60 - m), "to " + number(next)];
}

function lines(h, m, mode) {
    return mode === "talk" ? talk(h, m) : exact(h, m);
}
