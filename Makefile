SHELL := powershell.exe
.SHELLFLAGS := -NoProfile -ExecutionPolicy Bypass -Command

MATLAB ?= matlab

SINE_SCRIPT := src/matlab/generate_sine_table.m
COMMAND_SCRIPT := src/matlab/generate_command_tables.m
DEMO_SCRIPT := src/matlab/demo_fm_modulation.m
ANALYSIS_DIR := generated/audio

.PHONY: all deps tables sine commands demo clean help

all: tables demo

deps:
	if (-not (Get-Command "$(MATLAB)" -ErrorAction SilentlyContinue)) { throw "MATLAB not found on PATH. Install MATLAB and the Signal Processing Toolbox." }
	Write-Host "Required MATLAB support: Signal Processing Toolbox for the demo target."

tables: sine commands

sine: deps
	$(MATLAB) -batch "run('$(SINE_SCRIPT)')"

commands: deps
	$(MATLAB) -batch "run('$(COMMAND_SCRIPT)')"

demo: deps
	$(MATLAB) -batch "run('$(DEMO_SCRIPT)')"

clean:
	Remove-Item -LiteralPath "$(ANALYSIS_DIR)" -Recurse -Force -ErrorAction SilentlyContinue
	Get-ChildItem -Path . -Recurse -Filter *.asv -File -ErrorAction SilentlyContinue | Remove-Item -Force -ErrorAction SilentlyContinue

help:
	Write-Host "Targets:"
	Write-Host "  make deps     Check for MATLAB"
	Write-Host "  make sine     Regenerate SineMem.coe"
	Write-Host "  make commands Regenerate command tables"
	Write-Host "  make demo     Run the MATLAB FM modulation demo"
	Write-Host "  make clean    Remove generated analysis artifacts"
