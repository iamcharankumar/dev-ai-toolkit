#!/bin/bash

# Git commit message suggester using Ollama
git-suggest() {
    # Check for staged changes
    if git diff --cached --quiet; then
        echo "❌ No staged changes. Run 'git add' first."
        return 1
    fi

    # Get the diff (truncated to avoid blowing context window)
    local diff=$(git diff --cached | head -c 8000)

    echo "🤖 Thinking about a commit message..."

    # Get suggestion from Ollama
    local message=$(echo "$diff" | ollama run "$OLLAMA_MODEL" "
You are a Git expert. Write a conventional commit message for the diff provided via stdin.

Rules:
- Format: <type>(<scope>): <description>
- Types: feat, fix, docs, style, refactor, test, chore
- Keep description under 50 chars
- Be specific, not generic

Return ONLY the commit message. No explanations.")

    if [ -z "$message" ]; then
        echo "❌ Failed to generate a message. Is Ollama running?"
        return 1
    fi

    echo ""
    echo "📝 Suggested message:"
    echo "$message"
    echo ""

    read "choice?Use this message? (y/e/n): "

    case $choice in
        y|Y)
            git commit -m "$message"
            echo "✅ Committed!"
            ;;
        e|E)
            git commit -e -m "$message"
            ;;
        *)
            echo "❌ Cancelled"
            return 1
            ;;
    esac
}

alias gcm='git-suggest'