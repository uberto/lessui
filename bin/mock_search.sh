#!/bin/bash

# Mock search script that returns randomized results in the same format as the real search tool
# Usage: ./mock_search.sh /path/to/documents "search query"

DOCUMENTS_PATH=$1
QUERY=$2

# Check if arguments are provided
if [ -z "$DOCUMENTS_PATH" ] || [ -z "$QUERY" ]; then
    echo "Usage: $0 /path/to/documents \"search query\""
    exit 1
fi

# Use query length to determine number of results (for deterministic testing)
QUERY_LENGTH=${#QUERY}

# If query contains 'empty', return no results
if [[ "$QUERY" == *empty* ]]; then
    exit 0
fi

# If query contains 'error', return an error
if [[ "$QUERY" == *error* ]]; then
    echo "Error: Simulated search error" >&2
    exit 1
fi

# Generate a number of results (1-3) based on query length
NUM_RESULTS=$(( (QUERY_LENGTH % 3) + 1 ))

# Sample PDF filenames
PDF_FILES=("document1.pdf" "report.pdf" "manual.pdf" "guidelines.pdf" "reference.pdf")

# Generate results
for i in $(seq 1 $NUM_RESULTS); do
    # Random file from the list
    FILE_INDEX=$((RANDOM % ${#PDF_FILES[@]}))
    FILENAME=${PDF_FILES[$FILE_INDEX]}
    
    # Random page number (1-20)
    PAGE=$((RANDOM % 20 + 1))
    
    # Random score (0.70-0.99)
    SCORE=$(awk -v min=70 -v max=99 'BEGIN{srand(); print (min+rand()*(max-min+1))/100}')
    
    # Print result in the expected format
    echo "[$i] From: $DOCUMENTS_PATH/$FILENAME (Page $PAGE)"
    echo "Score: $SCORE"
    echo "────────────────────────────────────────────────────────────────"
    echo "This is a sample text snippet that contains the query term \"$QUERY\" with some"
    echo "surrounding context to show how the search results would appear in the actual"
    echo "application. The text is generated randomly for testing purposes."
    echo "────────────────────────────────────────────────────────────────"
    echo ""
done

exit 0
