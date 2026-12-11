
#### Warm, sequential (seconds per pass over the 53 files; per run the median of rounds 6-10)

| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---:|---|---:|---:|---:|---:|
| FOP 2.10 default (base-14, not embedded) | 0.375 | 0.370-0.402 | 0.402, 0.375, 0.370 | 606 | 1.00 | 0.38 | 0 |
| FOP 2.10 sys-fonts (embedded TrueType) | 0.999 | 0.992-1.004 | 0.992, 0.999, 1.004 | 226 | 2.67 | 1.00 | 0 |
| XmlServer 1.0.1 net8, workstation GC | 0.702 | 0.695-0.704 | 0.702, 0.695, 0.704 | 303 | 1.87 | 0.70 | 0 |
| XmlServer 1.0.1 net10, workstation GC | 0.693 | 0.681-0.694 | 0.694, 0.681, 0.693 | 308 | 1.85 | 0.69 | 0 |
| XmlServer 1.0.1 net8, server GC + DATAS | 0.660 | 0.646-0.663 | 0.660, 0.663, 0.646 | 323 | 1.76 | 0.66 | 0 |
| XmlServer 1.0.1 net10, server GC + DATAS | 0.652 | 0.635-0.663 | 0.663, 0.635, 0.652 | 327 | 1.74 | 0.65 | 0 |

#### Warm, 4 conversions in parallel (seconds per pass over the 53 files; per run the median of rounds 11-15)

| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---:|---|---:|---:|---:|---:|
| FOP 2.10 default (base-14, not embedded) | 0.162 | 0.162-0.163 | 0.162, 0.163, 0.162 | 1400 | 1.00 | 0.37 | 0 |
| FOP 2.10 sys-fonts (embedded TrueType) | 0.439 | 0.431-0.450 | 0.431, 0.439, 0.450 | 515 | 2.70 | 1.00 | 0 |
| XmlServer 1.0.1 net8, workstation GC | 0.398 | 0.389-0.411 | 0.411, 0.398, 0.389 | 535 | 2.45 | 0.91 | 0 |
| XmlServer 1.0.1 net10, workstation GC | 0.412 | 0.401-0.426 | 0.426, 0.412, 0.401 | 517 | 2.54 | 0.94 | 0 |
| XmlServer 1.0.1 net8, server GC + DATAS | 0.252 | 0.238-0.319 | 0.319, 0.238, 0.252 | 845 | 1.55 | 0.57 | 0 |
| XmlServer 1.0.1 net10, server GC + DATAS | 0.264 | 0.234-0.318 | 0.234, 0.264, 0.318 | 807 | 1.63 | 0.60 | 0 |

#### Warm, 8 conversions in parallel (seconds per pass over the 53 files; per run the median of rounds 11-15)

| Engine | Median of runs (s) | Spread of runs (s) | Run medians (s) | Pages / s | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---:|---|---:|---:|---:|---:|
| FOP 2.10 default (base-14, not embedded) | 0.124 | 0.123-0.125 | 0.124, 0.123, 0.125 | 1831 | 1.00 | 0.37 | 0 |
| FOP 2.10 sys-fonts (embedded TrueType) | 0.333 | 0.325-0.346 | 0.346, 0.333, 0.325 | 679 | 2.68 | 1.00 | 0 |
| XmlServer 1.0.1 net8, workstation GC | 0.459 | 0.451-0.462 | 0.451, 0.459, 0.462 | 464 | 3.71 | 1.38 | 0 |
| XmlServer 1.0.1 net10, workstation GC | 0.518 | 0.509-0.519 | 0.518, 0.509, 0.519 | 411 | 4.18 | 1.56 | 0 |
| XmlServer 1.0.1 net8, server GC + DATAS | 0.283 | 0.280-0.311 | 0.283, 0.280, 0.311 | 754 | 2.28 | 0.85 | 0 |
| XmlServer 1.0.1 net10, server GC + DATAS | 0.310 | 0.307-0.320 | 0.310, 0.320, 0.307 | 687 | 2.50 | 0.93 | 0 |

Pages per pass: fop 227, fop-sysfonts 226, xs-net8-wks 213, xs-net10-wks 213, xs-net8-srv 213, xs-net10-srv 213

#### Warm, sequential, per file (ms; median over the runs of the per-run median of rounds 6-10)

| File | fop | fop-sysfonts | xs-net8-wks | xs-net10-wks | xs-net8-srv | xs-net10-srv |
|---|---:|---:|---:|---:|---:|---:|
| advanced/barcode.fo | 2.8 | 15.9 | 4.1 | 4.1 | 3.9 | 4.0 |
| advanced/bleed-and-crop-marks.fo | 6.0 | 12.4 | 3.5 | 3.3 | 3.2 | 3.6 |
| advanced/giro.fo | 29.1 | 32.5 | 11.2 | 11.7 | 10.4 | 11.0 |
| advanced/rounded-corners.fo | 4.5 | 15.4 | 6.4 | 6.6 | 6.0 | 6.1 |
| basic/alignment.fo | 12.3 | 20.5 | 5.6 | 5.5 | 5.6 | 5.5 |
| basic/blockcontainer.fo | 4.3 | 13.0 | 6.2 | 6.5 | 6.3 | 6.3 |
| basic/border.fo | 2.8 | 11.2 | 4.4 | 3.9 | 4.4 | 3.8 |
| basic/bordershorthand.fo | 2.2 | 10.9 | 3.2 | 3.3 | 3.3 | 3.1 |
| basic/character.fo | 2.0 | 6.9 | 2.8 | 2.9 | 2.8 | 2.9 |
| basic/corresprop.fo | 3.1 | 16.2 | 5.5 | 5.5 | 5.3 | 5.4 |
| basic/extensive.fo | 7.2 | 16.3 | 11.6 | 10.9 | 10.6 | 10.5 |
| basic/fonts.fo | 3.1 | 21.3 | 13.5 | 13.6 | 13.2 | 13.6 |
| basic/hyphen.fo | 9.6 | 32.9 | 24.3 | 30.3 | 24.7 | 29.7 |
| basic/images.fo | 8.6 | 17.3 | 14.2 | 21.7 | 15.0 | 22.2 |
| basic/inhprop.fo | 3.2 | 17.6 | 5.5 | 5.4 | 5.6 | 5.1 |
| basic/instream.fo | 7.0 | 10.8 | 4.1 | 4.2 | 4.2 | 4.5 |
| basic/leader.fo | 8.8 | 21.1 | 13.9 | 12.8 | 12.6 | 12.7 |
| basic/link.fo | 2.6 | 13.2 | 4.9 | 5.0 | 5.0 | 4.9 |
| basic/list.fo | 26.1 | 37.1 | 43.4 | 44.9 | 39.8 | 38.6 |
| basic/newlinktest.fo | 3.3 | 18.7 | 6.8 | 6.6 | 6.6 | 6.6 |
| basic/normal.fo | 1.9 | 10.5 | 3.4 | 3.2 | 3.3 | 3.2 |
| basic/normalex.fo | 1.7 | 10.5 | 3.1 | 3.2 | 2.8 | 3.3 |
| basic/pdfoutline.fo | 16.4 | 44.4 | 53.2 | 50.1 | 48.1 | 44.8 |
| basic/readme.fo | 15.0 | 44.4 | 56.5 | 52.9 | 48.7 | 45.6 |
| basic/simple.fo | 1.7 | 6.0 | 2.4 | 2.4 | 2.1 | 2.4 |
| basic/table.fo | 6.1 | 11.1 | 8.7 | 8.4 | 8.7 | 8.0 |
| basic/tableunits.fo | 4.4 | 8.6 | 5.6 | 5.3 | 5.4 | 5.5 |
| basic/textdeko.fo | 2.5 | 14.1 | 5.6 | 5.5 | 5.5 | 5.3 |
| footnotes/columns.fo | 3.4 | 13.2 | 22.4 | 21.7 | 20.9 | 20.4 |
| footnotes/simple.fo | 2.6 | 11.1 | 10.9 | 11.7 | 10.8 | 11.4 |
| keeps_and_breaks/columnlevel1.fo | 7.5 | 21.5 | 16.9 | 16.5 | 16.8 | 15.8 |
| keeps_and_breaks/pagelevel1.fo | 3.2 | 9.7 | 5.4 | 5.2 | 5.6 | 5.3 |
| keeps_and_breaks/pagelevel2.fo | 5.6 | 21.0 | 11.9 | 12.0 | 11.5 | 11.3 |
| keeps_and_breaks/pagelevel3.fo | 5.6 | 18.3 | 10.9 | 10.1 | 10.4 | 10.7 |
| keeps_and_breaks/pagelevel4.fo | 8.4 | 20.6 | 19.4 | 18.9 | 18.3 | 18.0 |
| markers/hide.fo | 5.3 | 13.4 | 5.4 | 4.8 | 5.5 | 5.0 |
| pagination/allregions.fo | 2.0 | 11.4 | 3.9 | 3.8 | 3.8 | 3.7 |
| pagination/basic2.fo | 1.7 | 10.4 | 3.4 | 3.1 | 3.3 | 3.2 |
| pagination/franklin_2pageseqs.fo | 19.1 | 57.7 | 33.8 | 33.6 | 32.3 | 32.7 |
| pagination/franklin_alt.fo | 16.4 | 53.3 | 38.4 | 37.5 | 37.3 | 35.4 |
| pagination/franklin_rep.fo | 17.4 | 53.9 | 38.3 | 37.0 | 36.2 | 37.5 |
| region_body/simplecol.fo | 2.3 | 7.7 | 7.1 | 7.0 | 7.2 | 7.1 |
| region_body/simplecol2.fo | 2.8 | 10.3 | 16.2 | 15.6 | 14.4 | 14.7 |
| region_body/simplecol3.fo | 2.6 | 8.8 | 10.8 | 10.3 | 9.8 | 9.4 |
| region_body/simplecol4.fo | 2.7 | 8.9 | 15.6 | 15.7 | 14.8 | 13.9 |
| svg/embedding.fo | 20.6 | 28.9 | 11.5 | 12.1 | 11.2 | 11.5 |
| tables/background.fo | 5.8 | 10.6 | 8.9 | 7.5 | 8.3 | 7.7 |
| tables/borders.fo | 9.4 | 15.9 | 14.3 | 13.9 | 13.5 | 12.7 |
| tables/break.fo | 3.7 | 8.0 | 5.6 | 5.3 | 5.6 | 4.7 |
| tables/headfoot.fo | 8.3 | 18.0 | 14.4 | 13.7 | 13.5 | 11.9 |
| tables/keep.fo | 3.8 | 8.6 | 7.3 | 6.3 | 7.2 | 6.4 |
| tables/omit.fo | 7.1 | 16.5 | 13.7 | 11.6 | 12.4 | 11.2 |
| tables/space.fo | 4.6 | 8.8 | 5.7 | 4.3 | 5.4 | 4.9 |

Files where XmlServer is faster than FOP sys-fonts (sequential): xs-net8-wks 46/53, xs-net10-wks 44/53, xs-net8-srv 46/53, xs-net10-srv 44/53
Files where XmlServer is faster than FOP default (sequential): xs-net8-wks 5/53, xs-net10-wks 7/53, xs-net8-srv 5/53, xs-net10-srv 6/53

#### Cold CLI: one process per file (sum over 53 files of the per-file median of the repetitions)

| Engine | Sum of per-file medians (s) | Per-repetition sums (s) | Median file (ms) | vs FOP default | vs FOP sys-fonts | Failed |
|---|---:|---|---:|---:|---:|---:|
| fop | 28.0 | 28.1, 28.0, 28.0 | 467 | 1.00 | 0.76 | 0 |
| fop-sysfonts | 36.9 | 37.0, 36.9, 37.0 | 634 | 1.32 | 1.00 | 0 |
| xs-net10-srv | 44.3 | 44.5, 44.0, 44.2 | 784 | 1.58 | 1.20 | 0 |
| xs-net10-wks | 43.4 | 43.4, 43.3, 43.5 | 781 | 1.55 | 1.18 | 0 |
| xs-net8-srv | 37.5 | 37.7, 37.5, 37.6 | 672 | 1.34 | 1.02 | 0 |

| File | fop | fop-sysfonts | xs-net10-srv | xs-net10-wks | xs-net8-srv |
|---|---:|---:|---:|---:|---:|
| advanced/barcode.fo | 439 | 606 | 757 | 730 | 633 |
| advanced/bleed-and-crop-marks.fo | 729 | 884 | 784 | 772 | 666 |
| advanced/giro.fo | 936 | 1087 | 923 | 877 | 759 |
| advanced/rounded-corners.fo | 458 | 638 | 830 | 808 | 694 |
| basic/alignment.fo | 765 | 923 | 775 | 773 | 651 |
| basic/blockcontainer.fo | 444 | 570 | 757 | 740 | 660 |
| basic/border.fo | 450 | 585 | 765 | 763 | 665 |
| basic/bordershorthand.fo | 421 | 550 | 728 | 708 | 621 |
| basic/character.fo | 418 | 559 | 695 | 678 | 597 |
| basic/corresprop.fo | 428 | 637 | 765 | 747 | 647 |
| basic/extensive.fo | 777 | 959 | 922 | 901 | 778 |
| basic/fonts.fo | 455 | 657 | 1483 | 1363 | 1272 |
| basic/hyphen.fo | 554 | 761 | 912 | 903 | 764 |
| basic/images.fo | 567 | 698 | 869 | 862 | 711 |
| basic/inhprop.fo | 414 | 624 | 784 | 745 | 635 |
| basic/instream.fo | 736 | 867 | 781 | 781 | 669 |
| basic/leader.fo | 797 | 982 | 914 | 883 | 760 |
| basic/link.fo | 424 | 572 | 728 | 735 | 623 |
| basic/list.fo | 706 | 897 | 1065 | 1067 | 905 |
| basic/newlinktest.fo | 439 | 634 | 831 | 807 | 695 |
| basic/normal.fo | 408 | 548 | 710 | 695 | 607 |
| basic/normalex.fo | 416 | 559 | 721 | 711 | 611 |
| basic/pdfoutline.fo | 615 | 921 | 1084 | 1078 | 931 |
| basic/readme.fo | 630 | 920 | 1085 | 1070 | 929 |
| basic/simple.fo | 399 | 530 | 678 | 667 | 586 |
| basic/table.fo | 496 | 634 | 801 | 781 | 680 |
| basic/tableunits.fo | 459 | 618 | 768 | 750 | 667 |
| basic/textdeko.fo | 432 | 577 | 835 | 801 | 696 |
| footnotes/columns.fo | 456 | 616 | 845 | 843 | 712 |
| footnotes/simple.fo | 439 | 563 | 793 | 763 | 674 |
| keeps_and_breaks/columnlevel1.fo | 508 | 693 | 865 | 849 | 727 |
| keeps_and_breaks/pagelevel1.fo | 440 | 585 | 720 | 713 | 635 |
| keeps_and_breaks/pagelevel2.fo | 485 | 668 | 837 | 827 | 696 |
| keeps_and_breaks/pagelevel3.fo | 480 | 649 | 802 | 786 | 672 |
| keeps_and_breaks/pagelevel4.fo | 517 | 699 | 851 | 868 | 719 |
| markers/hide.fo | 712 | 880 | 776 | 786 | 677 |
| pagination/allregions.fo | 403 | 556 | 742 | 721 | 635 |
| pagination/basic2.fo | 412 | 560 | 717 | 695 | 613 |
| pagination/franklin_2pageseqs.fo | 615 | 902 | 1047 | 1027 | 852 |
| pagination/franklin_alt.fo | 580 | 848 | 1029 | 1026 | 867 |
| pagination/franklin_rep.fo | 595 | 851 | 1033 | 1026 | 877 |
| region_body/simplecol.fo | 428 | 571 | 717 | 712 | 626 |
| region_body/simplecol2.fo | 439 | 589 | 783 | 764 | 656 |
| region_body/simplecol3.fo | 441 | 604 | 748 | 730 | 633 |
| region_body/simplecol4.fo | 436 | 621 | 772 | 755 | 661 |
| svg/embedding.fo | 865 | 1033 | 869 | 859 | 736 |
| tables/background.fo | 491 | 612 | 774 | 764 | 670 |
| tables/borders.fo | 559 | 710 | 823 | 807 | 703 |
| tables/break.fo | 456 | 569 | 760 | 749 | 648 |
| tables/headfoot.fo | 554 | 710 | 855 | 816 | 709 |
| tables/keep.fo | 467 | 602 | 761 | 760 | 667 |
| tables/omit.fo | 527 | 660 | 826 | 800 | 704 |
| tables/space.fo | 476 | 575 | 756 | 747 | 650 |
