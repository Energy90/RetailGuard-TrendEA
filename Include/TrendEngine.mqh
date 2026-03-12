//+------------------------------------------------------------------+
//|                                                  TrendEngine.mqh |
//|                                        Copyright 2025, Clarence. |
//|                                              https://mcode.co.za |
//+------------------------------------------------------------------+
#property copyright "Copyright 2025, Clarence."
#property link      "https://mcode.co.za"

#ifndef __TREND_ENGINE_MQH__
#define __TREND_ENGINE_MQH__
//+------------------------------------------------------------------+
//| TrendEngine                                                      |
//| Responsible for market analysis and signal generation            |
//+------------------------------------------------------------------+

//+------------------------------------------------------------------+
//| TrendEngine                                                      |
//+------------------------------------------------------------------+

class TrendEngine
  {
private:

   int               emaFastHandle;
   int               emaSlowHandle;

   int               fastPeriod;
   int               slowPeriod;

public:

   void              Init(int fast,int slow)
     {
      fastPeriod=fast;
      slowPeriod=slow;

      emaFastHandle=iMA(_Symbol,PERIOD_H1,fastPeriod,0,MODE_EMA,PRICE_CLOSE);
      emaSlowHandle=iMA(_Symbol,PERIOD_H1,slowPeriod,0,MODE_EMA,PRICE_CLOSE);
     }

   int               GetTrendDirection()
     {
      double fast[1];
      double slow[1];

      if(CopyBuffer(emaFastHandle,0,0,1,fast)<=0)
         return 0;

      if(CopyBuffer(emaSlowHandle,0,0,1,slow)<=0)
         return 0;

      if(fast[0]>slow[0])
         return 1;

      if(fast[0]<slow[0])
         return -1;

      return 0;
     }

   bool              IsPullbackEntry(int trend)
     {
      double close1=iClose(_Symbol,PERIOD_H1,1);
      double close2=iClose(_Symbol,PERIOD_H1,2);

      double high2=iHigh(_Symbol,PERIOD_H1,2);
      double low2=iLow(_Symbol,PERIOD_H1,2);

      if(trend==1)
        {
         if(close1>close2 && close1>high2)
            return true;
        }

      if(trend==-1)
        {
         if(close1<close2 && close1<low2)
            return true;
        }

      return false;
     }
  };

#endif
//+------------------------------------------------------------------+
