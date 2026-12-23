from app.pipeline import said

ALL = ["cactus", "piano", "panda", "tofu", "koala", "mango", "sushi", "tango", "radio", "radar"]


def test_both_words():
    assert said(["piano", "cactus"], "Hola, soy Marta. Piano, cactus. Me encanta bailar.", ALL)
    assert said(["piano", "cactus"], "PIÀNO y CÁCTUS", ALL), "accents and capitals"
    assert said(["piano", "cactus"], "pianos and cactus", ALL), "a plural"
    assert said(["piano", "cactus"], "piano, cac tus", ALL), "a word heard as two"


def test_not_said():
    assert not said(["piano", "cactus"], "Hi, I'm Marta and I love the piano.", ALL), "one missing"
    assert not said(["piano", "cactus"], "", ALL), "silence"
    assert not said(["radio", "cactus"], "radar and cactus", ALL), "a similar but different word"


def test_reading_the_list_out():
    assert not said(["piano", "cactus"], " ".join(ALL), ALL)
    assert said(["piano", "cactus"], "piano cactus, I make sushi and dance tango", ALL), "a few others are fine"
