#!/bin/bash

# Local Development Server
# This script starts a Python HTTP server for testing Vibestr locally

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration
PORT=8081
HOST="0.0.0.0"
SERVE_DIR="docs"

echo -e "${BLUE}🚀 Starting Development Server${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Check that docs/ exists and has an index.html for GitHub Pages layout
if [ ! -f "$SERVE_DIR/index.html" ]; then
    echo -e "${RED}❌ Error: $SERVE_DIR/index.html not found${NC}"
    echo -e "${YELLOW}Please ensure your site files are in the '$SERVE_DIR/' directory (GitHub Pages configuration)${NC}"
    exit 1
fi

# Check Python version and start appropriate server
if command -v python3 &> /dev/null; then
    PYTHON_CMD="python3"
    echo -e "${GREEN}✅ Using Python 3${NC}"
elif command -v python &> /dev/null; then
    PYTHON_CMD="python"
    echo -e "${GREEN}✅ Using Python 2${NC}"
else
    echo -e "${RED}❌ Error: Python not found${NC}"
    echo -e "${YELLOW}Please install Python to run the development server${NC}"
    exit 1
fi

# Display server information
echo -e "${BLUE}📍 Server Details:${NC}"
echo -e "   Host: ${GREEN}${HOST}${NC}"
echo -e "   Port: ${GREEN}${PORT}${NC}"
echo -e "   URL:  ${GREEN}http://${HOST}:${PORT}${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Function to handle cleanup on script exit
cleanup() {
    echo -e "\n${YELLOW}🛑 Shutting down server...${NC}"
    echo -e "${GREEN}✅ Server stopped. Thanks for using Vibestr!${NC}"
    exit 0
}

# Set up signal handlers for graceful shutdown
trap cleanup SIGINT SIGTERM

echo -e "${GREEN}🌐 Starting HTTP server...${NC}"
echo -e "${BLUE}📝 Server logs will appear below:${NC}"
echo -e "${YELLOW}━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━${NC}"

# Simple static server. Note: no SPA fallback locally; use GitHub Pages 404.html for deep links.
if [ "$PYTHON_CMD" = "python3" ]; then
    ( cd "$SERVE_DIR" && $PYTHON_CMD -m http.server "$PORT" --bind "$HOST" )
else
    echo -e "${YELLOW}⚠️  Using Python 2 - limited logging available${NC}"
    ( cd "$SERVE_DIR" && $PYTHON_CMD -m SimpleHTTPServer "$PORT" )
fi
