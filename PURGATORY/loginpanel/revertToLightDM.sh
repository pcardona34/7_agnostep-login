#!/bin/bash

sudo -v

sudo systemctl stop loginpanel.service
sudo systemctl start lightdm.service
