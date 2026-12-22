package pk.edu.comsats.csc418;

/**
 * Personal formula for RegNo FA23-BSE-197 (N = 197).
 * K = (N mod 9) + 2 = 8 + 2 = 10
 * C =  N mod 13     = 2
 * score(x) = x * K + C = 10x + 2
 */
public final class Score {

    public static final int N = 197;
    public static final long K = (N % 9) + 2;   // 10
    public static final long C = N % 13;        // 2

    private Score() { }

    /** Pure formula, easy to unit test. Overflow throws ArithmeticException. */
    public static long score(long x) {
        return Math.addExact(Math.multiplyExact(x, K), C);
    }

    /**
     * Parses the raw query value and applies the formula.
     * Missing, empty or non-numeric input throws IllegalArgumentException (mapped to HTTP 400).
     */
    public static long scoreFromParam(String raw) {
        if (raw == null || raw.isBlank()) {
            throw new IllegalArgumentException("missing parameter x");
        }
        try {
            return score(Long.parseLong(raw.trim()));
        } catch (NumberFormatException e) {
            throw new IllegalArgumentException("x must be an integer: " + raw);
        }
    }
}
