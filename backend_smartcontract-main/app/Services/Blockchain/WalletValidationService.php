<?php

namespace App\Services\Blockchain;

use App\Models\User;
use Exception;
use Illuminate\Support\Facades\Log;

class WalletValidationService
{
    protected $blockchainService;

    public function __construct()
    {
        $this->blockchainService = new BlockchainService();
    }

    /**
     * Valida que el usuario tenga fondos suficientes para una transacción
     *
     * @param User $user Usuario a validar
     * @param float $requiredEth ETH requeridos para la transacción (opcional)
     * @return array ['valid' => bool, 'message' => string, 'balance_eth' => float]
     */
    public function validateUserFunds(User $user, float $requiredEth = 0): array
    {
        try {
            // Validar que el usuario tenga wallet
            if (!$user->wallet_address) {
                return [
                    'valid' => false,
                    'message' => 'No tienes una billetera asignada. Por favor, contacta al administrador.',
                    'balance_eth' => 0,
                ];
            }

            // Obtener balance del usuario
            $balanceWei = $this->blockchainService->getBalance($user->wallet_address);
            $balanceEth = (float)$this->blockchainService->weiToEther($balanceWei);

            Log::info('Wallet validation', [
                'user_id' => $user->id,
                'wallet' => $user->wallet_address,
                'balance_eth' => $balanceEth,
                'required_eth' => $requiredEth,
            ]);

            // Calcular costo de gas estimado (gas_limit * gas_price)
            $gasLimit = config('blockchain.gas_limit', 3000000);
            $gasPrice = config('blockchain.gas_price', '20000000000'); // 20 Gwei
            $gasCostWei = bcmul((string)$gasLimit, (string)$gasPrice);
            $gasCostEth = (float)$this->blockchainService->weiToEther($gasCostWei);

            // Total requerido: valor + gas
            $totalRequired = $requiredEth + $gasCostEth;

            // Validar fondos suficientes
            if ($balanceEth < $totalRequired) {
                $deficit = $totalRequired - $balanceEth;

                return [
                    'valid' => false,
                    'message' => sprintf(
                        "Fondos insuficientes.\n\n" .
                        "Balance actual: %.4f ETH\n" .
                        "Requerido: %.4f ETH\n" .
                        "  - Valor: %.4f ETH\n" .
                        "  - Gas estimado: %.4f ETH\n\n" .
                        "Te faltan: %.4f ETH\n\n" .
                        "Por favor, recarga tu billetera antes de continuar.",
                        $balanceEth,
                        $totalRequired,
                        $requiredEth,
                        $gasCostEth,
                        $deficit
                    ),
                    'balance_eth' => $balanceEth,
                    'required_eth' => $totalRequired,
                    'deficit_eth' => $deficit,
                ];
            }

            // Fondos suficientes
            return [
                'valid' => true,
                'message' => sprintf(
                    "Fondos verificados correctamente.\n\n" .
                    "Balance: %.4f ETH\n" .
                    "Costo total: %.4f ETH\n" .
                    "Sobrante después de la transacción: %.4f ETH",
                    $balanceEth,
                    $totalRequired,
                    $balanceEth - $totalRequired
                ),
                'balance_eth' => $balanceEth,
                'required_eth' => $totalRequired,
            ];

        } catch (Exception $e) {
            Log::error('Error validating user funds', [
                'user_id' => $user->id,
                'error' => $e->getMessage(),
            ]);

            return [
                'valid' => false,
                'message' => 'Error al verificar fondos: ' . $e->getMessage(),
                'balance_eth' => 0,
            ];
        }
    }

    /**
     * Valida fondos antes de crear un contrato
     */
    public function validateForContractCreation(User $landlord, User $tenant): array
    {
        $errors = [];

        // Validar fondos del propietario
        $landlordValidation = $this->validateUserFunds($landlord, 0);
        if (!$landlordValidation['valid']) {
            $errors['landlord'] = [
                'user' => $landlord->name,
                'role' => 'Propietario',
                'message' => $landlordValidation['message'],
            ];
        }

        // Validar fondos del inquilino
        $tenantValidation = $this->validateUserFunds($tenant, 0);
        if (!$tenantValidation['valid']) {
            $errors['tenant'] = [
                'user' => $tenant->name,
                'role' => 'Inquilino',
                'message' => $tenantValidation['message'],
            ];
        }

        if (!empty($errors)) {
            $message = "⚠️ FONDOS INSUFICIENTES\n\n";

            foreach ($errors as $error) {
                $message .= "👤 {$error['role']}: {$error['user']}\n";
                $message .= $error['message'] . "\n\n";
            }

            return [
                'valid' => false,
                'message' => $message,
                'errors' => $errors,
            ];
        }

        return [
            'valid' => true,
            'message' => 'Ambos usuarios tienen fondos suficientes.',
        ];
    }

    /**
     * Valida fondos antes de aprobar un contrato
     */
    public function validateForContractApproval(User $tenant): array
    {
        return $this->validateUserFunds($tenant, 0);
    }

    /**
     * Valida fondos antes de realizar un pago
     */
    public function validateForPayment(User $tenant, float $paymentAmountEth): array
    {
        return $this->validateUserFunds($tenant, $paymentAmountEth);
    }
}
