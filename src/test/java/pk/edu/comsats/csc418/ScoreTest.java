package pk.edu.comsats.csc418;

import static org.junit.jupiter.api.Assertions.assertEquals;
import static org.junit.jupiter.api.Assertions.assertThrows;

import org.junit.jupiter.api.Test;

/** Tests for the personal formula score(x) = 10x + 2 (N = 197). */
class ScoreTest {

    @Test void constantsMatchRegNo() {
        assertEquals(10, Score.K);
        assertEquals(2, Score.C);
    }

    @Test void scoreOfPositive() { assertEquals(52, Score.score(5)); }

    @Test void scoreOfZero() { assertEquals(2, Score.score(0)); }

    @Test void scoreOfNegative() { assertEquals(-28, Score.score(-3)); }

    @Test void parsesNumericParam() { assertEquals(72, Score.scoreFromParam("7")); }

    @Test void missingParamRejected() {
        assertThrows(IllegalArgumentException.class, () -> Score.scoreFromParam(null));
        assertThrows(IllegalArgumentException.class, () -> Score.scoreFromParam(""));
    }

    @Test void nonNumericParamRejected() {
        assertThrows(IllegalArgumentException.class, () -> Score.scoreFromParam("abc"));
    }

    @Test void overflowRejected() {
        assertThrows(ArithmeticException.class, () -> Score.score(Long.MAX_VALUE));
    }
}
