/// SplitMix64 with rejection sampling, persisted by the campaign transaction.
/// This is the reproducible development RNG, not a production randomness policy.
pub(crate) fn roll(state: &mut u64, sides: u32) -> u32 {
    assert!(sides > 0);
    let threshold = 0_u64.wrapping_sub(sides as u64) % sides as u64;
    loop {
        *state = state.wrapping_add(0x9e3779b97f4a7c15);
        let mut n = *state;
        n = (n ^ (n >> 30)).wrapping_mul(0xbf58476d1ce4e5b9);
        n = (n ^ (n >> 27)).wrapping_mul(0x94d049bb133111eb);
        n ^= n >> 31;
        if n >= threshold {
            return (n % sides as u64 + 1) as u32;
        }
    }
}
