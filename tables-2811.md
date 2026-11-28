
#### Warm, sequential (seconds per pass over the 53 files; per run the median of rounds 6-10)

| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---:|---|---:|---:|---:|---:|
| FOP 2.10 default (base-14, not embedded) | 0.398 | 0.388-0.407 | 0.388, 0.398, 0.407 | 570 | 1.00 | 0.40 | 0 |
| FOP 2.10 sys-fonts (embedded TrueType) | 1.000 | 0.992-1.007 | 1.007, 1.000, 0.992 | 226 | 2.51 | 1.00 | 0 |
| XmlServer 1.0.1-rc.5 net8, workstation GC | 0.675 | 0.668-0.677 | 0.668, 0.677, 0.675 | 315 | 1.70 | 0.68 | 0 |
| XmlServer 1.0.1-rc.5 net10, workstation GC | 0.671 | 0.653-0.672 | 0.671, 0.672, 0.653 | 317 | 1.69 | 0.67 | 0 |
| XmlServer 1.0.1-rc.5 net8, server GC + DATAS | 0.634 | 0.634-0.638 | 0.634, 0.634, 0.638 | 336 | 1.59 | 0.63 | 0 |
| XmlServer 1.0.1-rc.5 net10, server GC + DATAS | 0.629 | 0.628-0.632 | 0.629, 0.628, 0.632 | 339 | 1.58 | 0.63 | 0 |

#### Warm, 4 conversions in parallel (seconds per pass over the 53 files; per run the median of rounds 11-15)

| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---:|---|---:|---:|---:|---:|
| FOP 2.10 default (base-14, not embedded) | 0.166 | 0.165-0.168 | 0.168, 0.166, 0.165 | 1368 | 1.00 | 0.38 | 0 |
| FOP 2.10 sys-fonts (embedded TrueType) | 0.431 | 0.429-0.459 | 0.429, 0.431, 0.459 | 524 | 2.60 | 1.00 | 0 |
| XmlServer 1.0.1-rc.5 net8, workstation GC | 0.388 | 0.373-0.392 | 0.392, 0.373, 0.388 | 550 | 2.34 | 0.90 | 0 |
| XmlServer 1.0.1-rc.5 net10, workstation GC | 0.394 | 0.393-0.403 | 0.394, 0.403, 0.393 | 541 | 2.37 | 0.91 | 0 |
| XmlServer 1.0.1-rc.5 net8, server GC + DATAS | 0.251 | 0.246-0.261 | 0.246, 0.251, 0.261 | 847 | 1.52 | 0.58 | 0 |
| XmlServer 1.0.1-rc.5 net10, server GC + DATAS | 0.295 | 0.230-0.329 | 0.329, 0.230, 0.295 | 723 | 1.78 | 0.68 | 0 |

#### Warm, 8 conversions in parallel (seconds per pass over the 53 files; per run the median of rounds 11-15)

| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---:|---|---:|---:|---:|---:|
| FOP 2.10 default (base-14, not embedded) | 0.124 | 0.123-0.129 | 0.124, 0.123, 0.129 | 1836 | 1.00 | 0.35 | 0 |
| FOP 2.10 sys-fonts (embedded TrueType) | 0.352 | 0.333-0.445 | 0.445, 0.352, 0.333 | 642 | 2.84 | 1.00 | 0 |
| XmlServer 1.0.1-rc.5 net8, workstation GC | 0.445 | 0.439-0.481 | 0.439, 0.481, 0.445 | 478 | 3.60 | 1.27 | 0 |
| XmlServer 1.0.1-rc.5 net10, workstation GC | 0.506 | 0.480-0.522 | 0.480, 0.522, 0.506 | 421 | 4.09 | 1.44 | 0 |
| XmlServer 1.0.1-rc.5 net8, server GC + DATAS | 0.324 | 0.313-0.387 | 0.313, 0.324, 0.387 | 657 | 2.62 | 0.92 | 0 |
| XmlServer 1.0.1-rc.5 net10, server GC + DATAS | 0.306 | 0.288-0.475 | 0.306, 0.288, 0.475 | 696 | 2.48 | 0.87 | 0 |

Pages per pass: fop 227, fop-sysfonts 226, xs-net8-wks 213, xs-net10-wks 213, xs-net8-srv 213, xs-net10-srv 213

#### Warm, sequential, per file (ms; median over the runs of the per-run median of rounds 6-10)

| File | fop | fop-sysfonts | xs-net8-wks | xs-net10-wks | xs-net8-srv | xs-net10-srv |
|---|---:|---:|---:|---:|---:|---:|
| advanced/barcode.fo | 2.9 | 16.5 | 4.4 | 3.9 | 4.3 | 4.2 |
| advanced/bleed-and-crop-marks.fo | 6.0 | 12.7 | 3.5 | 3.4 | 3.4 | 3.5 |
| advanced/giro.fo | 26.8 | 32.8 | 9.2 | 10.2 | 9.9 | 9.8 |
| advanced/rounded-corners.fo | 4.7 | 16.4 | 6.5 | 6.0 | 5.9 | 5.9 |
| basic/alignment.fo | 14.2 | 23.4 | 5.2 | 5.5 | 5.5 | 5.2 |
| basic/blockcontainer.fo | 4.3 | 12.7 | 6.5 | 6.3 | 6.4 | 6.2 |
| basic/border.fo | 3.0 | 11.0 | 4.8 | 4.2 | 4.2 | 4.2 |
| basic/bordershorthand.fo | 2.3 | 10.6 | 3.5 | 3.4 | 3.5 | 3.3 |
| basic/character.fo | 2.2 | 7.0 | 3.0 | 3.1 | 3.0 | 2.9 |
| basic/corresprop.fo | 3.0 | 16.4 | 5.8 | 5.6 | 5.7 | 5.5 |
| basic/extensive.fo | 7.5 | 16.1 | 10.9 | 10.2 | 10.5 | 9.8 |
| basic/fonts.fo | 3.4 | 21.6 | 13.7 | 13.3 | 13.4 | 13.4 |
| basic/hyphen.fo | 13.8 | 40.3 | 22.6 | 30.3 | 22.4 | 29.4 |
| basic/images.fo | 9.2 | 17.5 | 17.1 | 21.4 | 15.9 | 21.5 |
| basic/inhprop.fo | 3.1 | 17.5 | 5.4 | 5.5 | 5.1 | 5.5 |
| basic/instream.fo | 8.1 | 11.6 | 4.2 | 4.0 | 4.2 | 3.9 |
| basic/leader.fo | 8.4 | 21.7 | 13.5 | 12.5 | 12.3 | 11.8 |
| basic/link.fo | 2.8 | 13.0 | 4.9 | 4.8 | 5.0 | 4.9 |
| basic/list.fo | 24.5 | 37.5 | 42.2 | 41.2 | 39.1 | 38.1 |
| basic/newlinktest.fo | 3.7 | 18.7 | 6.4 | 6.6 | 6.4 | 6.3 |
| basic/normal.fo | 2.1 | 11.1 | 3.3 | 3.4 | 3.5 | 3.6 |
| basic/normalex.fo | 2.0 | 10.5 | 3.4 | 3.2 | 3.4 | 3.3 |
| basic/pdfoutline.fo | 16.0 | 43.4 | 50.7 | 49.6 | 47.1 | 43.1 |
| basic/readme.fo | 15.6 | 42.3 | 52.6 | 48.8 | 46.5 | 42.1 |
| basic/simple.fo | 1.9 | 6.4 | 2.5 | 2.5 | 2.5 | 2.6 |
| basic/table.fo | 6.0 | 11.7 | 9.5 | 7.6 | 8.4 | 7.6 |
| basic/tableunits.fo | 4.3 | 8.9 | 5.5 | 5.1 | 5.7 | 4.9 |
| basic/textdeko.fo | 2.9 | 14.1 | 5.3 | 5.1 | 5.5 | 5.1 |
| footnotes/columns.fo | 3.8 | 13.5 | 24.7 | 21.6 | 20.0 | 20.0 |
| footnotes/simple.fo | 2.8 | 11.1 | 10.8 | 11.2 | 10.5 | 10.5 |
| keeps_and_breaks/columnlevel1.fo | 7.6 | 22.0 | 16.2 | 16.2 | 15.7 | 15.0 |
| keeps_and_breaks/pagelevel1.fo | 3.2 | 9.7 | 5.6 | 5.5 | 5.4 | 5.4 |
| keeps_and_breaks/pagelevel2.fo | 5.7 | 20.7 | 12.0 | 11.8 | 10.7 | 11.1 |
| keeps_and_breaks/pagelevel3.fo | 5.8 | 17.8 | 10.5 | 10.0 | 9.9 | 10.0 |
| keeps_and_breaks/pagelevel4.fo | 8.9 | 20.6 | 18.6 | 17.9 | 17.9 | 17.3 |
| markers/hide.fo | 5.4 | 12.9 | 5.1 | 5.3 | 5.1 | 5.0 |
| pagination/allregions.fo | 2.2 | 10.8 | 3.9 | 3.6 | 3.9 | 3.9 |
| pagination/basic2.fo | 1.9 | 10.6 | 3.5 | 3.3 | 3.4 | 3.5 |
| pagination/franklin_2pageseqs.fo | 19.3 | 54.9 | 32.5 | 32.6 | 32.1 | 31.2 |
| pagination/franklin_alt.fo | 16.8 | 53.6 | 36.1 | 34.7 | 35.1 | 34.0 |
| pagination/franklin_rep.fo | 17.6 | 52.4 | 35.4 | 35.7 | 35.3 | 35.5 |
| region_body/simplecol.fo | 2.4 | 8.2 | 8.3 | 6.8 | 6.7 | 7.1 |
| region_body/simplecol2.fo | 3.3 | 10.2 | 15.8 | 15.2 | 14.5 | 14.2 |
| region_body/simplecol3.fo | 2.8 | 9.0 | 9.5 | 9.9 | 9.6 | 9.3 |
| region_body/simplecol4.fo | 3.1 | 9.5 | 15.5 | 14.9 | 14.3 | 13.9 |
| svg/embedding.fo | 21.4 | 30.8 | 11.9 | 10.5 | 10.1 | 10.1 |
| tables/background.fo | 6.1 | 10.7 | 7.7 | 7.2 | 8.4 | 7.5 |
| tables/borders.fo | 11.0 | 16.8 | 15.9 | 13.2 | 13.6 | 12.2 |
| tables/break.fo | 3.8 | 7.9 | 5.5 | 4.9 | 5.5 | 4.9 |
| tables/headfoot.fo | 8.4 | 18.4 | 14.7 | 13.2 | 13.2 | 11.9 |
| tables/keep.fo | 4.0 | 9.0 | 7.0 | 6.4 | 6.8 | 6.4 |
| tables/omit.fo | 7.7 | 16.3 | 13.0 | 11.4 | 11.7 | 10.5 |
| tables/space.fo | 4.9 | 8.8 | 5.2 | 4.7 | 5.4 | 4.9 |

Files where XmlServer is faster than FOP sys-fonts (sequential): xs-net8-wks 45/53, xs-net10-wks 44/53, xs-net8-srv 46/53, xs-net10-srv 47/53
Files where XmlServer is faster than FOP default (sequential): xs-net8-wks 6/53, xs-net10-wks 7/53, xs-net8-srv 6/53, xs-net10-srv 6/53

#### Cold CLI: one process per file (sum over 53 files of the per-file median of the repetitions)

| Engine | Sum of per-file medians (s) | Per-repetition sums (s) | Median file (ms) | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---|---:|---:|---:|---:|
| fop | 28.9 | 29.1, 28.8, 28.9 | 481 | 1.00 | 0.77 | 0 |
| fop-sysfonts | 37.8 | 38.0, 37.7, 37.7 | 646 | 1.31 | 1.00 | 0 |
| xs-net10-srv | 42.6 | 42.8, 42.4, 42.7 | 755 | 1.47 | 1.13 | 0 |
| xs-net10-wks | 41.6 | 41.7, 41.7, 41.7 | 741 | 1.44 | 1.10 | 0 |
| xs-net8-srv | 36.0 | 36.3, 36.2, 35.9 | 642 | 1.25 | 0.95 | 0 |
| xp | 35.7 | 35.8, 35.7, 35.6 | 654 | 1.23 | 0.94 | 0 |

| File | fop | fop-sysfonts | xs-net10-srv | xs-net10-wks | xs-net8-srv | xp |
|---|---:|---:|---:|---:|---:|---:|
| advanced/barcode.fo | 456 | 614 | 716 | 714 | 609 | 653 |
| advanced/bleed-and-crop-marks.fo | 749 | 900 | 754 | 725 | 639 | 675 |
| advanced/giro.fo | 941 | 1120 | 851 | 824 | 713 | 703 |
| advanced/rounded-corners.fo | 480 | 639 | 799 | 782 | 664 | 708 |
| basic/alignment.fo | 784 | 944 | 754 | 730 | 623 | 689 |
| basic/blockcontainer.fo | 467 | 604 | 716 | 723 | 631 | 640 |
| basic/border.fo | 465 | 589 | 755 | 739 | 642 | 659 |
| basic/bordershorthand.fo | 442 | 571 | 694 | 680 | 599 | 651 |
| basic/character.fo | 428 | 575 | 676 | 654 | 589 | 607 |
| basic/corresprop.fo | 451 | 654 | 732 | 721 | 614 | 616 |
| basic/extensive.fo | 799 | 966 | 857 | 836 | 721 | 771 |
| basic/fonts.fo | 471 | 673 | 1452 | 1287 | 1220 | 1256 |
| basic/hyphen.fo | 571 | 792 | 879 | 851 | 733 | 654 |
| basic/images.fo | 585 | 712 | 819 | 813 | 688 | 688 |
| basic/inhprop.fo | 446 | 643 | 748 | 717 | 622 | 666 |
| basic/instream.fo | 758 | 887 | 733 | 737 | 640 | 638 |
| basic/leader.fo | 812 | 997 | 873 | 853 | 721 | 722 |
| basic/link.fo | 435 | 597 | 706 | 699 | 611 | 695 |
| basic/list.fo | 728 | 916 | 1043 | 1030 | 862 | 782 |
| basic/newlinktest.fo | 455 | 660 | 799 | 794 | 683 | 707 |
| basic/normal.fo | 430 | 561 | 696 | 671 | 597 | 643 |
| basic/normalex.fo | 437 | 590 | 685 | 674 | 597 | 585 |
| basic/pdfoutline.fo | 641 | 919 | 1044 | 1022 | 882 | 788 |
| basic/readme.fo | 642 | 914 | 1057 | 1035 | 889 | 750 |
| basic/simple.fo | 423 | 557 | 661 | 649 | 574 | 647 |
| basic/table.fo | 496 | 646 | 771 | 755 | 653 | 649 |
| basic/tableunits.fo | 481 | 610 | 743 | 724 | 642 | 653 |
| basic/textdeko.fo | 450 | 604 | 797 | 784 | 666 | 676 |
| footnotes/columns.fo | 476 | 624 | 817 | 808 | 687 | 718 |
| footnotes/simple.fo | 448 | 592 | 760 | 735 | 634 | 624 |
| keeps_and_breaks/columnlevel1.fo | 545 | 703 | 852 | 817 | 707 | 659 |
| keeps_and_breaks/pagelevel1.fo | 448 | 604 | 708 | 684 | 600 | 610 |
| keeps_and_breaks/pagelevel2.fo | 494 | 687 | 819 | 794 | 680 | 634 |
| keeps_and_breaks/pagelevel3.fo | 495 | 658 | 772 | 761 | 653 | 614 |
| keeps_and_breaks/pagelevel4.fo | 531 | 716 | 829 | 809 | 690 | 630 |
| markers/hide.fo | 738 | 892 | 742 | 754 | 641 | 656 |
| pagination/allregions.fo | 414 | 590 | 714 | 696 | 606 | 647 |
| pagination/basic2.fo | 436 | 578 | 687 | 674 | 596 | 618 |
| pagination/franklin_2pageseqs.fo | 639 | 890 | 993 | 979 | 807 | 632 |
| pagination/franklin_alt.fo | 598 | 872 | 991 | 995 | 817 | 636 |
| pagination/franklin_rep.fo | 609 | 871 | 986 | 993 | 816 | 629 |
| region_body/simplecol.fo | 450 | 592 | 707 | 697 | 612 | 620 |
| region_body/simplecol2.fo | 455 | 621 | 754 | 740 | 634 | 609 |
| region_body/simplecol3.fo | 456 | 621 | 727 | 705 | 613 | 616 |
| region_body/simplecol4.fo | 460 | 623 | 743 | 734 | 639 | 611 |
| svg/embedding.fo | 895 | 1058 | 829 | 807 | 710 | 699 |
| tables/background.fo | 505 | 615 | 741 | 739 | 644 | 673 |
| tables/borders.fo | 565 | 735 | 793 | 776 | 668 | 660 |
| tables/break.fo | 471 | 566 | 732 | 710 | 628 | 655 |
| tables/headfoot.fo | 557 | 719 | 811 | 795 | 694 | 667 |
| tables/keep.fo | 484 | 620 | 746 | 741 | 637 | 650 |
| tables/omit.fo | 547 | 665 | 803 | 772 | 677 | 661 |
| tables/space.fo | 478 | 608 | 729 | 707 | 631 | 654 |
