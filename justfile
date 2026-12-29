setup:
    blood --version

check:
    blood check
    blood lint
    blood test

clean:
    rm -rf .blood
