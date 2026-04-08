#!/bin/bash

cd skills

mkdir -p hackernews
curl  -o hackernews/SKILL.md \
    https://raw.githubusercontent.com/vm0-ai/vm0-skills/4cd260b3e7f171f6c6d3218d1124ba71fc564b73/hackernews/SKILL.md
