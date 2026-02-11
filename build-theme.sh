#!/bin/bash

# Touring Places WordPress Theme - Build Script
# This script builds the React app and packages the WordPress theme

echo "======================================"
echo "Touring Places Theme Builder"
echo "======================================"
echo ""

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# Check if node_modules exists
if [ ! -d "node_modules" ]; then
    echo -e "${YELLOW}Installing dependencies...${NC}"
    npm install
    if [ $? -ne 0 ]; then
        echo -e "${RED}Failed to install dependencies${NC}"
        exit 1
    fi
fi

# Clean previous build
echo -e "${YELLOW}Cleaning previous build...${NC}"
rm -rf tpsa-theme/dist/

# Build the project
echo -e "${YELLOW}Building React application...${NC}"
npm run build

if [ $? -ne 0 ]; then
    echo -e "${RED}Build failed!${NC}"
    exit 1
fi

# Verify build output
if [ ! -d "tpsa-theme/dist" ]; then
    echo -e "${RED}Build directory not found!${NC}"
    exit 1
fi

echo -e "${GREEN}Build completed successfully!${NC}"
echo ""

# Ask if user wants to create a zip file
read -p "Create a ZIP file for WordPress upload? (y/n) " -n 1 -r
echo ""

if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo -e "${YELLOW}Creating ZIP file...${NC}"
    
    cd tpsa-theme
    
    # Remove old zip if exists
    rm -f ../tpsa-theme.zip
    
    # Create new zip
    zip -r ../tpsa-theme.zip . -x "*.git*" -x "*node_modules*" -x "*.DS_Store"
    
    cd ..
    
    if [ -f "tpsa-theme.zip" ]; then
        echo -e "${GREEN}ZIP file created: tpsa-theme.zip${NC}"
        echo -e "${GREEN}Size: $(du -h tpsa-theme.zip | cut -f1)${NC}"
    else
        echo -e "${RED}Failed to create ZIP file${NC}"
        exit 1
    fi
fi

echo ""
echo -e "${GREEN}======================================"
echo "Build process complete!"
echo "======================================${NC}"
echo ""
echo "Next steps:"
echo "1. Upload tpsa-theme/ folder to wp-content/themes/"
echo "   OR upload tpsa-theme.zip via WordPress admin"
echo "2. Activate the theme in WordPress"
echo "3. Go to Settings → Permalinks and save"
echo ""
echo "For detailed instructions, see DEPLOYMENT.md"
echo ""
