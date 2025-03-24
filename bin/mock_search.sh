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

# Actual PDF filenames from the documents folder
PDF_FILES=("design.pdf" "ruleset.pdf" "readme.pdf")

# Generate results
for i in $(seq 1 $NUM_RESULTS); do
    # Select a file based on query to make results deterministic
    # Use a hash of the query to select a file
    HASH_SUM=$(echo -n "$QUERY$i" | md5sum | tr -d -c 0-9 | cut -c 1-10)
    FILE_INDEX=$((HASH_SUM % ${#PDF_FILES[@]}))
    FILENAME=${PDF_FILES[$FILE_INDEX]}
    
    # Always use page 1 or 2 to ensure compatibility with test PDFs
    PAGE=$((RANDOM % 2 + 1))
    
    # Random score (0.70-0.99)
    SCORE=$(awk -v min=70 -v max=99 'BEGIN{srand(); print (min+rand()*(max-min+1))/100}')
    
    # Print result in the expected format
    echo "[$i] From: $DOCUMENTS_PATH/$FILENAME (Page $PAGE)"
    echo "Score: $SCORE"
    echo "────────────────────────────────────────────────────────────────"
    
    # Different text snippets for each PDF file
    if [[ "$FILENAME" == "design.pdf" ]]; then
        echo "The design document outlines the architecture and components of the system."
        echo "When searching for \"$QUERY\", we found relevant sections that describe the"
        echo "implementation details and design considerations for this feature."
    elif [[ "$FILENAME" == "ruleset.pdf" ]]; then
        echo "According to the ruleset documentation, all queries like \"$QUERY\" must follow"
        echo "the established conventions. This ensures consistency across the application"
        echo "and maintains the integrity of the search functionality."
    elif [[ "$FILENAME" == "readme.pdf" ]]; then
        echo "The README explains how to use the search feature with terms such as \"$QUERY\"."
        echo "It provides examples and best practices for effective searching and"
        echo "describes the expected behavior when using different search parameters."
    else
        echo "This document contains information related to \"$QUERY\" and provides"
        echo "context about how this term is used within the application."
    fi
    
    echo "────────────────────────────────────────────────────────────────"
    echo ""
done

exit 0
