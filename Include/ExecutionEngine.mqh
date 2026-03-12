//+------------------------------------------------------------------+
//|                                              ExecutionEngine.mqh |
//|                                        Copyright 2025, Clarence. |
//|                                              https://mcode.co.za |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Clarence."
#property link      "https://mcode.co.za"


#ifndef __EXECUTION_ENGINE_MQH__
#define __EXECUTION_ENGINE_MQH__

//+------------------------------------------------------------------+
//| ExecutionEngine                                                  |
//+------------------------------------------------------------------+

#include <Trade/Trade.mqh>
//+------------------------------------------------------------------+
//| ExecutionEngine                                                  |
//| Handles order placement and position sizing                      |
//+------------------------------------------------------------------+

class ExecutionEngine
  {
private:

   CTrade            trade;

   int               atrHandle;
   double            riskPercent;

   double            maxSpreadPoints;
   double atrSLMultiplier;
double riskReward;

public:

   void              Init(double risk,int atrPeriod,double atrMultiplier,double rr,int maxSpread)
     {
      riskPercent = risk;
      atrSLMultiplier = atrMultiplier;
      riskReward = rr;
      maxSpreadPoints = maxSpread;

      atrHandle = iATR(_Symbol, PERIOD_H1, atrPeriod);
     }

   bool              SpreadOK()
     {
      long spread = SymbolInfoInteger(_Symbol, SYMBOL_SPREAD);

      if(spread > maxSpreadPoints)
        {
         Print("[RetailGuard] Spread too high: ",spread);;
         return false;
        }

      return true;
     }

   double            CalculateLotSize(double stopDistance)
     {
      double balance = AccountInfoDouble(ACCOUNT_BALANCE);

      double riskAmount = balance * (riskPercent / 100.0);

      double tickValue = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_VALUE);
      double tickSize  = SymbolInfoDouble(_Symbol, SYMBOL_TRADE_TICK_SIZE);

      if(tickValue <= 0 || tickSize <= 0)
         return 0;

      double valuePerPoint = tickValue / tickSize;

      double stopPoints = stopDistance / _Point;

      double lot = riskAmount / (stopPoints * valuePerPoint);

      double minLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MIN);
      double maxLot  = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_MAX);
      double lotStep = SymbolInfoDouble(_Symbol, SYMBOL_VOLUME_STEP);

      lot = MathMax(minLot, lot);
      lot = MathMin(maxLot, lot);

      lot = MathFloor(lot / lotStep) * lotStep;

      lot = NormalizeDouble(lot, 2);

      return lot;
     }

   void              ExecuteTrade(int direction)
     {
      if(!SpreadOK())
         return;

      double atr[1];

      if(CopyBuffer(atrHandle,0,0,1,atr)<=0)
        {
         Print("ATR buffer copy failed");
         return;
        }

      double stopDistance = atr[0] * atrSLMultiplier;

      double ask = SymbolInfoDouble(_Symbol, SYMBOL_ASK);
      double bid = SymbolInfoDouble(_Symbol, SYMBOL_BID);

      double sl,tp;
      double lot = CalculateLotSize(stopDistance);

      if(lot <= 0)
        {
         Print("Lot size calculation failed");
         return;
        }

      bool result=false;

      if(direction==1)
        {
         sl = ask - stopDistance;
         tp = ask + stopDistance * riskReward;

         result = trade.Buy(lot,_Symbol,ask,sl,tp);
        }

      if(direction==-1)
        {
         sl = bid + stopDistance;
         tp = bid - stopDistance * riskReward;

         result = trade.Sell(lot,_Symbol,bid,sl,tp);
        }

      if(!result)
        {
         Print("[RetailGuard] Trade failed. Code: ",trade.ResultRetcode());
        }
      else
        {
         Print("[RetailGuard] Trade opened. Ticket: ",trade.ResultOrder());
        }
     }
  };

#endif
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
