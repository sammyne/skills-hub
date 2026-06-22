#!/bin/bash

cd skills

mkdir -p hacker-news
curl  -o hacker-news/SKILL.md \
    https://raw.githubusercontent.com/vm0-ai/vm0-skills/4cd260b3e7f171f6c6d3218d1124ba71fc564b73/hackernews/SKILL.md

mkdir -p llm-wiki
curl -o llm-wiki/SKILL.md \
    https://raw.githubusercontent.com/NousResearch/hermes-agent/v2026.4.16/skills/research/llm-wiki/SKILL.md

mkdir -p architect
curl -o architect/SKILL.md \
    https://raw.githubusercontent.com/study8677/architecture-copilot/49f2ec82d9963f71937012a080f7d6fd6b530165/skills/architecture-copilot/SKILL.md
sed -i '' 's/^name:.*/name: architect/' architect/SKILL.md
sed -i '' 's/Architecture Copilot/Architect/g' architect/SKILL.md
