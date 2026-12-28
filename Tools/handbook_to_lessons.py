#!/usr/bin/env python3
"""Turns Content/handbook.md into the lessons the game teaches.

Run from the repo root, after every change to the handbook:

    python3 Tools/handbook_to_lessons.py

Each `##` chapter becomes a chapter of the Learn page and each `###` section a lesson.
A lesson is cut into pages: a new page starts at each paragraph that opens with a bold
label ("**Example A — ...**", "**Edge case:**", ...). Text between a chapter's title and
its first section becomes an "Overview" lesson.

The output shape is the one `Handbook` decodes (see Handbook.swift).
"""

import json
import re
import sys
from pathlib import Path

SOURCE = Path("Content/handbook.md")
OUTPUT = Path("Packages/SudokuCore/Sources/SudokuGame/Learning/Handbook.json")

# Chapters that aren't lessons.
SKIPPED_CHAPTERS = {"Contents"}

# Lessons that end with exercises on a board, by lesson id.
PRACTICE = {"naked-single": "nakedSingle"}

# One-line summaries for the lessons whose text opens straight on an example.
SUMMARIES = {
    "naked-pair": "Two cells of a house hold the same two candidates, which leave its other cells.",
    "naked-triple": "Three cells of a house hold only three candidates between them.",
    "naked-quadruple": "Four cells of a house hold only four candidates between them.",
    "hidden-pair": "Two digits have the same two places in a house, so those cells hold nothing else.",
    "hidden-triple": "Three digits have only three places between them in a house.",
    "hidden-quadruple-and-larger-subsets": "Four or more digits confined to as many cells of a house.",
    "x-wing": "A digit has the same two places in two rows, which rules it out of the rest of those columns.",
    "swordfish": "The X-Wing on three rows and three columns.",
    "jellyfish": "The X-Wing on four rows and four columns.",
    "how-to-read-the-examples": "What the candidate lists and arrows of the examples mean.",
    "xy-wing": "A pivot {X,Y} sees two wings {X,Z} and {Y,Z}: one of them holds Z.",
    "simple-coloring-color-trap": "A candidate that sees both colors of one digit is false.",
    "intersection-edge-cases": "Where pointing and claiming stop working.",
    "uniqueness-checklist": "What to check before trusting a uniqueness deduction.",
    "answers-and-reasoning": "The answers to the recognition exercises.",
    "a-checklist-before-making-any-elimination": "Questions to ask before removing a candidate.",
}


def slug(text):
    text = re.sub(r"\(.*?\)", "", text)  # "Naked single (sole candidate)" -> "naked-single"
    text = re.sub(r"[^a-z0-9]+", "-", text.lower())
    return text.strip("-")


def unnumbered(title):
    return re.sub(r"^\d+(\.\d+)*\.?\s+", "", title).strip()


def plain(text):
    text = re.sub(r"\[([^\]]+)\]\([^)]*\)", r"\1", text)
    return re.sub(r"[*`]", "", text)


def blocks(lines):
    """Markdown lines -> blocks, in the JSON shape of the Swift `Block` enum."""
    result = []
    index = 0

    while index < len(lines):
        line = lines[index]

        if not line.strip() or line.startswith("---"):
            index += 1
        elif line.startswith("```"):
            index += 1
            code = []
            while not lines[index].startswith("```"):
                code.append(lines[index])
                index += 1
            index += 1
            while code and not code[-1].strip():
                code.pop()
            result.append({"code": {"_0": "\n".join(code)}})
        elif line.startswith("|"):
            rows = []
            while index < len(lines) and lines[index].startswith("|"):
                cells = [cell.strip() for cell in lines[index].strip().strip("|").split("|")]
                if not all(re.fullmatch(r":?-+:?", cell) for cell in cells):
                    rows.append(cells)
                index += 1
            result.append({"table": {"_0": rows}})
        elif re.match(r"^(- |\d+\. )", line):
            ordered = line[0].isdigit()
            items = []
            while index < len(lines) and re.match(r"^(- |\d+\. )", lines[index]):
                items.append(re.sub(r"^(- |\d+\. )", "", lines[index]).strip())
                index += 1
            result.append({"list": {"_0": items, "ordered": ordered}})
        else:
            paragraph = []
            while index < len(lines) and lines[index].strip() and not re.match(
                r"^(```|\||- |\d+\. |---)", lines[index]
            ):
                paragraph.append(re.sub(r"^>\s?", "", lines[index]).strip())
                index += 1
            result.append({"paragraph": {"_0": " ".join(paragraph)}})

    return result


def starts_page(block):
    """Whether `block` opens with a bold label, like "**Example A — row.**"."""
    return "paragraph" in block and block["paragraph"]["_0"].startswith("**")


def pages(lines):
    result = [[]]

    for block in blocks(lines):
        if starts_page(block) and result[-1]:
            result.append([])
        result[-1].append(block)

    return [{"blocks": page} for page in result if page]


def summary(lesson_id, lesson_pages):
    """One sentence about the lesson: its own summary, or the first sentence of its text
    that isn't an example, without markup or a leading label like "Rule:"."""
    if lesson_id in SUMMARIES:
        return SUMMARIES[lesson_id]

    for page in lesson_pages:
        for block in page["blocks"]:
            if "paragraph" not in block:
                continue

            text = block["paragraph"]["_0"]
            if text.startswith("**") and not re.match(r"^\*\*[^*]*[Rr]ule:\*\*", text):
                continue

            text = re.sub(r"^[A-Z][A-Za-z -]*:\s*", "", plain(text))  # "Rule: ..."
            sentence = re.split(r"(?<=[.!?:])\s", text)[0].strip().rstrip(":")
            if sentence:
                return sentence[0].upper() + sentence[1:]
    return ""


def main():
    lines = SOURCE.read_text(encoding="utf-8").split("\n")
    chapters = []
    section = None  # the lines of the lesson being read
    in_code = False

    for line in lines:
        if line.startswith("```"):
            in_code = not in_code

        if not in_code and line.startswith("## "):
            title = unnumbered(line[3:])
            chapters.append({"title": title, "sections": [("Overview", [])]})
            section = chapters[-1]["sections"][-1][1]
        elif not in_code and line.startswith("### "):
            chapters[-1]["sections"].append((unnumbered(line[4:]), []))
            section = chapters[-1]["sections"][-1][1]
        elif section is not None:
            section.append(line)

    handbook = {"chapters": []}
    seen = {}

    for chapter in chapters:
        if chapter["title"] in SKIPPED_CHAPTERS:
            continue

        chapter_id = slug(chapter["title"])
        lessons = []

        for title, body in chapter["sections"]:
            lesson_pages = pages(body)
            if not lesson_pages:
                continue

            lessons.append({"title": title, "pages": lesson_pages})

        handbook["chapters"].append({"id": chapter_id, "title": chapter["title"], "lessons": lessons})

    # Ids: the title's slug when no other lesson has it, else prefixed by the chapter's.
    counts = {}
    for chapter in handbook["chapters"]:
        for lesson in chapter["lessons"]:
            counts[slug(lesson["title"])] = counts.get(slug(lesson["title"]), 0) + 1

    for chapter in handbook["chapters"]:
        for lesson in chapter["lessons"]:
            base = slug(lesson["title"])
            lesson_id = base if counts[base] == 1 else f"{chapter['id']}-{base}"
            if lesson_id in seen:
                sys.exit(f"Two lessons would share the id {lesson_id}")
            seen[lesson_id] = True

            ordered = {
                "id": lesson_id,
                "title": lesson["title"],
                "summary": summary(lesson_id, lesson["pages"]),
                "pages": lesson["pages"],
            }
            if lesson_id in PRACTICE:
                ordered["practice"] = PRACTICE[lesson_id]
            lesson.clear()
            lesson.update(ordered)

    missing = set(PRACTICE) - set(seen)
    if missing:
        sys.exit(f"No lesson for the practice of: {', '.join(sorted(missing))}")

    OUTPUT.write_text(
        json.dumps(handbook, ensure_ascii=False, indent=1) + "\n", encoding="utf-8"
    )

    count = sum(len(chapter["lessons"]) for chapter in handbook["chapters"])
    print(f"{len(handbook['chapters'])} chapters, {count} lessons -> {OUTPUT}")


if __name__ == "__main__":
    main()
