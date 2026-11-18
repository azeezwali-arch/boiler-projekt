#!/bin/bash


sudo tar -cvzf /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz ~/viktig_data

sha256sum /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz > /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz.sha256

sha256sum -c /mnt/backup/viktig_data_$(date +%Y%m%d).tar.gz.sha256