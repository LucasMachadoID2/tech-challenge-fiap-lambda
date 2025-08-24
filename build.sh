#!/bin/bash
echo "🚀 Building ALL Lambda packages..."

# Função para construir um pacote Lambda
build_lambda() {
    local name=$1
    local requirements=$2
    local source_files=$3
    local output_zip=$4
    local build_dir="build-$name"

    echo "📦 Building $name package..."
    
    # Criar diretório de build
    mkdir -p $build_dir

    # Instalar dependências
    if [ -f "$requirements" ]; then
        pip install \
            -r "$requirements" \
            -t ./$build_dir \
            --platform manylinux2014_x86_64 \
            --implementation cp \
            --python-version 3.12 \
            --only-binary=:all: \
            --upgrade
    fi

    # Copiar arquivos fonte
    echo "📁 Copying source files for $name..."
    for file in $source_files; do
        if [ -f "$file" ] || [ -d "$file" ]; then
            cp -r "$file" $build_dir/
        else
            echo "⚠️  Warning: $file not found"
        fi
    done

    # Criar ZIP
    echo "🗜️ Creating $output_zip..."
    cd $build_dir && zip -r "../$output_zip" . && cd ..

    # Limpar
    rm -rf $build_dir
    echo "✅ $name build completed! File: $output_zip"
    echo "📦 Package size: $(du -h $output_zip | cut -f1)"
    echo ""
}

# Build Authorizer (usa todas as dependências)
build_lambda "authorizer" \
    "requirements.txt" \
    "src/*" \
    "function.zip"

# Build Custom Challenge (instala apenas boto3)
echo "📦 Building Custom Challenge package..."
mkdir -p build-custom-challenge

# Instalar apenas boto3 para custom challenge
pip install \
    boto3==1.34.0 \
    -t ./build-custom-challenge \
    --platform manylinux2014_x86_64 \
    --implementation cp \
    --python-version 3.12 \
    --only-binary=:all: \
    --upgrade

cp src/handlers/custom_challenge.py build-custom-challenge/
cd build-custom-challenge && zip -r ../custom-challenge.zip . && cd ..
rm -rf build-custom-challenge

echo "✅ Custom Challenge build completed! File: custom-challenge.zip"
echo "📦 Package size: $(du -h custom-challenge.zip | cut -f1)"
echo ""

echo "🎉 All builds completed successfully!"