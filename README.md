devfiles: the lab zip and the GitHub Pages zip of every release, and the session sources.

Moved here from main on 2026-12-04: GitHub Pages publishes main, and with these files its upload reached 11.5 GB,
over the 10 GB limit, so v32.43 to v32.45 never went live. The site itself is about 0.5 GB.

Zips over 90 MB are stored in parts:  cat NAME.part-* > NAME  then compare  shasum -a 256 NAME  with NAME.parts.txt
