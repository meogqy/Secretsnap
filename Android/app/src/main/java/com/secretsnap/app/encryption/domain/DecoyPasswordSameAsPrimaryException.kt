/*
 *   Copyright 2020-2026 Leon Latsch
 */

package com.secretsnap.app.encryption.domain

class DecoyPasswordSameAsPrimaryException : IllegalArgumentException("Decoy password cannot match primary password")
