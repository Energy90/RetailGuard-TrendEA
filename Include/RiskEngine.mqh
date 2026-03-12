//+------------------------------------------------------------------+
//|                                                   RiskEngine.mqh |
//|                                        Copyright 2025, Clarence. |
//|                                              https://mcode.co.za |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Clarence."
#property link      "https://mcode.co.za"

#ifndef __RISK_ENGINE_MQH__
#define __RISK_ENGINE_MQH__
//+------------------------------------------------------------------+
//| RiskEngine                                                       |
//| Handles account protection and trading permissions               |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| RiskEngine                                                       |
//+------------------------------------------------------------------+

class RiskEngine
  {
private:

   double            maxDrawdownPercent;

public:

   void              Init(double maxDD)
     {
      maxDrawdownPercent=maxDD;

      Print("[RetailGuard] RiskEngine Initialized");
     }

   bool              CanTrade()
     {
      double balance=AccountInfoDouble(ACCOUNT_BALANCE);
      double equity=AccountInfoDouble(ACCOUNT_EQUITY);

      if(balance<=0)
         return false;

      double drawdown=((balance-equity)/balance)*100.0;

      if(drawdown>maxDrawdownPercent)
        {
         Print("[RetailGuard] Trading disabled: Max drawdown exceeded");
         return false;
        }

      return true;
     }
  };;

#endif
//+------------------------------------------------------------------+
