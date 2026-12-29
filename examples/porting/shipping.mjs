// Shipping charges in integer cents, with an inclusive free-shipping cutoff.
export function shipping(subtotal, member) {
  return member || subtotal >= 5000 ? 0 : 795;
}
