export BLOOD_CPU := "generic"

default: check

# Typecheck the package.
check *ARGS:
    blood check {{ARGS}}

# Run all tests.
test *ARGS:
    blood test {{ARGS}}

# Run the package entry point.
run *ARGS:
    blood run {{ARGS}}

# Build the package.
build *ARGS:
    blood build {{ARGS}}

# Run lints.
lint *ARGS:
    blood lint {{ARGS}}
