#!/bin/bash
echo "Настроенные языки программирования: Java, C#, Perl, Bash."
read -p "Введите язык программирования для запуска Sonarqube: " lang
case "$lang" in
  Java)
    echo "Запущен скрипт для анализа языка Java..."
    bash run_lang_sh/run_java_analysis.sh
    ;;
  C#)
    echo "Запущен скрипт для анализа языка C#..."
    bash run_lang_sh/run_csharp_analysis.sh
    ;;
  Perl)
    echo "Запущен скрипт для анализа языка Perl..."
    bash run_lang_sh/run_perl_analysis.sh
    ;;
  Bash)
    echo "Запущен скрипт для анализа языка Bash..."
    bash run_lang_sh/run_bash_analysis.sh
    ;;
  *)
    echo "Язык '$lang' не настроен."
    exit 1
    ;;
esac

