//+------------------------------------------------------------------+
//|                                           RetailGuardTrendEA.mq5 |
//|                                        Copyright 2025, Clarence. |
//|                                              https://mcode.co.za |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Clarence."
#property link      "https://mcode.co.za"
#property version   "1.00"
//+------------------------------------------------------------------+
//| Expert initialization function                                   |
//+------------------------------------------------------------------+
//+------------------------------------------------------------------+
//| RetailGuard Trend EA - H1 Edition                                |
//| Version 1.0                                                      |
//+------------------------------------------------------------------+

#include <Trade/Trade.mqh>
#include "..\Include\TrendEngine.mqh"
#include "..\Include\ExecutionEngine.mqh"
#include "..\Include\RiskEngine.mqh"

//+------------------------------------------------------------------+
//| User Settings                                                    |
//+------------------------------------------------------------------+

input double Risk_Percent      = 1.0;
input int    Fast_EMA_Period   = 50;
input int    Slow_EMA_Period   = 200;
input int    ATR_Period        = 14;
input double ATR_SL_Multiplier = 1.5;
input double RiskReward        = 2.2;
input int    MaxSpreadPoints   = 30;
input double MaxDrawdown       = 20.0;

TrendEngine trendEngine;
ExecutionEngine executionEngine;
RiskEngine riskEngine;

datetime lastBarTime=0;

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void Log(string message)
  {
   Print("[RetailGuard] ",message);
  }

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
bool IsNewBar()
  {
   datetime currentBar=iTime(_Symbol,PERIOD_H1,0);

   if(currentBar!=lastBarTime)
     {
      lastBarTime=currentBar;
      return true;
     }

   return false;
  }

//+------------------------------------------------------------------+
//|  Initialization                                                  |
//+------------------------------------------------------------------+
int OnInit()
{
   trendEngine.Init(Fast_EMA_Period,Slow_EMA_Period);

   executionEngine.Init(
      Risk_Percent,
      ATR_Period,
      ATR_SL_Multiplier,
      RiskReward,
      MaxSpreadPoints
   );

   riskEngine.Init(MaxDrawdown);

   Log("EA Initialized");

   return(INIT_SUCCEEDED);
}

//+------------------------------------------------------------------+
//|                                                                  |
//+------------------------------------------------------------------+
void OnTick()
  {
   if(!IsNewBar())
      return;

   if(!riskEngine.CanTrade())
     {
      Log("Trading blocked by RiskEngine");
      return;
     }

   if(PositionSelect(_Symbol))
      return;

   int trend=trendEngine.GetTrendDirection();

   if(trend==0)
      return;

   Log("Trend detected");

   if(!trendEngine.IsPullbackEntry(trend))
      return;

   Log("Entry signal detected");

   executionEngine.ExecuteTrade(trend);
  }
//+------------------------------------------------------------------+
