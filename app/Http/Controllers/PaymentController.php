<?php

namespace App\Http\Controllers;

use App\Models\Pendaftaran;
use Illuminate\Http\JsonResponse;
use Illuminate\View\View;

class PaymentController extends Controller
{
    public function show(string $token): View
    {
        $registration = Pendaftaran::with(['order.payment', 'dokter', 'paketSunat'])
            ->where('token', $token)
            ->firstOrFail();

        return view('mobile.tiket', compact('registration'));
    }

    public function status(string $token): JsonResponse
    {
        $payment = Pendaftaran::where('token', $token)
            ->with('order.payment')
            ->firstOrFail()
            ->order
            ->payment;

        return response()->json([
            'status' => $payment->payment_status,
            'paid' => $payment->payment_status === 'paid',
        ]);
    }
}
