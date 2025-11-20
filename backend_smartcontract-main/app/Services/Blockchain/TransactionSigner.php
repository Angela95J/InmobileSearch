<?php

namespace App\Services\Blockchain;

use Elliptic\EC;
use kornrunner\Keccak;
use Exception;

class TransactionSigner
{
    /**
     * Sign a transaction with a private key - Implementación manual compatible con Ganache
     *
     * @param array $txData Transaction data
     * @param string $privateKey Private key (with or without 0x prefix)
     * @param int $chainId Chain ID
     * @return string Signed transaction in hex format
     */
    public static function signTransaction(array $txData, string $privateKey, int $chainId): string
    {
        // Remove 0x prefix from private key if present
        $privateKey = str_replace('0x', '', $privateKey);

        \Log::info('TransactionSigner - Input data', [
            'txData' => $txData,
            'chainId' => $chainId,
        ]);

        try {
            // Preparar datos de la transacción
            $nonce = self::hexToInt($txData['nonce'] ?? '0x0');
            $gasPrice = self::hexToInt($txData['gasPrice'] ?? '0x4a817c800');
            $gasLimit = self::hexToInt($txData['gas'] ?? '0x2dc6c0');
            $to = str_replace('0x', '', $txData['to'] ?? '');
            $value = self::hexToInt($txData['value'] ?? '0x0');
            $data = str_replace('0x', '', $txData['data'] ?? '');

            \Log::info('TransactionSigner - Decoded values', [
                'nonce' => $nonce,
                'gasPrice' => $gasPrice,
                'gasLimit' => $gasLimit,
                'to' => $to,
                'value' => $value,
                'data_length' => strlen($data),
            ]);

            // Crear array RLP para el hash de la transacción
            $rlpData = [
                self::encodeInt($nonce),
                self::encodeInt($gasPrice),
                self::encodeInt($gasLimit),
                hex2bin($to),
                self::encodeInt($value),
                hex2bin($data),
            ];

            // Codificar RLP
            $rlpEncoded = self::rlpEncode($rlpData);

            // Hash de la transacción
            $txHash = Keccak::hash($rlpEncoded, 256);

            \Log::info('TransactionSigner - Transaction hash', [
                'hash' => $txHash,
            ]);

            // Firmar con elliptic curve (secp256k1)
            $ec = new EC('secp256k1');
            $key = $ec->keyFromPrivate($privateKey, 'hex');
            $signature = $key->sign($txHash, ['canonical' => true]);

            $r = str_pad($signature->r->toString(16), 64, '0', STR_PAD_LEFT);
            $s = str_pad($signature->s->toString(16), 64, '0', STR_PAD_LEFT);
            $v = $signature->recoveryParam + 27; // Para transacciones legacy: 27 o 28

            \Log::info('TransactionSigner - Signature components', [
                'v' => $v,
                'r' => $r,
                's' => $s,
            ]);

            // Crear transacción firmada en formato RLP
            $signedRlpData = [
                self::encodeInt($nonce),
                self::encodeInt($gasPrice),
                self::encodeInt($gasLimit),
                hex2bin($to),
                self::encodeInt($value),
                hex2bin($data),
                chr($v), // v como byte
                hex2bin($r),
                hex2bin($s),
            ];

            $signedRlpEncoded = self::rlpEncode($signedRlpData);
            $serialized = bin2hex($signedRlpEncoded);

            \Log::info('TransactionSigner - Transaction signed', [
                'serialized_length' => strlen($serialized),
                'serialized' => $serialized,
            ]);

            // Return serialized signed transaction with 0x prefix
            return '0x' . $serialized;

        } catch (Exception $e) {
            \Log::error('TransactionSigner - Error signing transaction', [
                'error' => $e->getMessage(),
                'trace' => $e->getTraceAsString(),
            ]);
            throw $e;
        }
    }

    /**
     * Convert hex string to integer
     */
    private static function hexToInt(string $hex): int
    {
        $hex = str_replace('0x', '', $hex);
        return $hex === '' ? 0 : hexdec($hex);
    }

    /**
     * Encode integer to RLP format
     */
    private static function encodeInt(int $value): string
    {
        if ($value == 0) {
            return '';
        }
        $hex = dechex($value);
        if (strlen($hex) % 2 !== 0) {
            $hex = '0' . $hex;
        }
        return hex2bin($hex);
    }

    /**
     * Simple RLP encoding
     */
    private static function rlpEncode(array $input): string
    {
        if (count($input) === 0) {
            return chr(0xc0);
        }

        $output = '';
        foreach ($input as $item) {
            if (is_string($item)) {
                $len = strlen($item);
                if ($len === 1 && ord($item) < 0x80) {
                    $output .= $item;
                } elseif ($len <= 55) {
                    $output .= chr(0x80 + $len) . $item;
                } else {
                    $lenBin = self::encodeInt($len);
                    $output .= chr(0xb7 + strlen($lenBin)) . $lenBin . $item;
                }
            }
        }

        $len = strlen($output);
        if ($len <= 55) {
            return chr(0xc0 + $len) . $output;
        } else {
            $lenBin = self::encodeInt($len);
            return chr(0xf7 + strlen($lenBin)) . $lenBin . $output;
        }
    }
}
