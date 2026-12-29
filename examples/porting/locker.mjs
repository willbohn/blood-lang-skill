// Bill each started four-hour block. Return -1 for an invalid request.
export function lockerFee(hours, tier) {
  if (hours < 0 || hours > 48) return -1;
  const cents = tier === "standard" ? 180 : tier === "réduit" ? 90 : -1;
  if (cents < 0) return -1;
  return Math.ceil(hours / 4) * cents;
}
