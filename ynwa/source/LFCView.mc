using Toybox.WatchUi as Ui;
using Toybox.Graphics as Gfx;
using Toybox.System as Sys;
using Toybox.Lang as Lang;
using Toybox.Application as App;
using Toybox.ActivityMonitor as ActivityMonitor;
using Toybox.Timer as Timer;

enum {
  SCREEN_SHAPE_CIRC = 0x000001,
  SCREEN_SHAPE_SEMICIRC = 0x000002,
  SCREEN_SHAPE_RECT = 0x000003
}

class LFCView extends Ui.WatchFace {

    // globals
    var debug = false;
    var timer1;
    var timer_timeout = 80;
    var timer_steps = timer_timeout;
    var count = 0;
    var disable = true;

    // sensors / status
    var battery = 0;
    var bluetooth = true;

    // time
    var hour = null;
    var minute = null;
    var day = null;
    var day_of_week = null;
    var month_str = null;
    var month = null;

    // layout
    var vert_layout = false;
    var canvas_h = 0;
    var canvas_w = 0;
    var canvas_shape = 0;
    var canvas_rect = false;
    var canvas_circ = false;
    var canvas_semicirc = false;
    var canvas_tall = false;
    var canvas_r240 = false;

    // settings
    var set_leading_zero = true;
    // bitmaps
    var b_lfc = null;
    
    var dw = null;
    var dh = null;
    var b_width = null;
    
    
    //analog
    var background_color = Gfx.COLOR_BLACK;
	var showSeconds = true;    
    var colorHandLine=0x000000;
    var colorHandFill=0xFFAA55;	

    function initialize() {
     Ui.WatchFace.initialize();
    }


    function onLayout(dc) {

      // w,h of canvas
      canvas_w = dc.getWidth();
      canvas_h = dc.getHeight();

      // check the orientation
      if ( canvas_h > (canvas_w*1.2) ) {
        vert_layout = true;
      } else {
        vert_layout = false;
      }

      // let's grab the canvas shape
      var deviceSettings = Sys.getDeviceSettings();
      canvas_shape = deviceSettings.screenShape;

      if (debug) {
        Sys.println(Lang.format("canvas_shape: $1$", [canvas_shape]));
      }

      // find out the type of screen on the device
      canvas_tall = (vert_layout && canvas_shape == SCREEN_SHAPE_RECT) ? true : false;
      canvas_rect = (canvas_shape == SCREEN_SHAPE_RECT && !vert_layout) ? true : false;
      canvas_circ = (canvas_shape == SCREEN_SHAPE_CIRC) ? true : false;
      canvas_semicirc = (canvas_shape == SCREEN_SHAPE_SEMICIRC) ? true : false;
      canvas_r240 =  (canvas_w == 240 && canvas_w == 240) ? true : false;

      // set offsets based on screen type
      // positioning for different screen layouts
      if (canvas_tall) {
      }
      if (canvas_rect) {
      }
      if (canvas_circ) {
        if (canvas_r240) {
        } else {
        }
      }
      if (canvas_semicirc) {
      }
      
      dw = dc.getWidth();
      dh = dc.getHeight();

      b_width = 240/2;
      
    }


    //! Called when this View is brought to the foreground. Restore
    //! the state of this View and prepare it to be shown. This includes
    //! loading resources into memory.
    function onShow() {
    }


    //! Update the view
    function onUpdate(dc) {
      // grab time objects
      var clockTime = Sys.getClockTime();
      var date = Time.Gregorian.info(Time.now(),0);

      // define time, day, month variables
      hour = clockTime.hour;
      minute = clockTime.min;
      day = date.day;
      month = date.month;
      day_of_week = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM).day_of_week;
      month_str = Time.Gregorian.info(Time.now(), Time.FORMAT_MEDIUM).month;

      // grab battery
      var stats = Sys.getSystemStats();
      var batteryRaw = stats.battery;
      battery = batteryRaw > batteryRaw.toNumber() ? (batteryRaw + 1).toNumber() : batteryRaw.toNumber();

      // do we have bluetooth?
      var deviceSettings = Sys.getDeviceSettings();
      bluetooth = deviceSettings.phoneConnected;

	  var amPM=(hour<12)?"AM":"PM";
	  var info = ActivityMonitor.getInfo();
	  
	  var mySteps=info.steps;
	  
      // 12-hour support
      if (hour > 12 || hour == 0) {
          if (!deviceSettings.is24Hour){
              hour = (hour == 0)?12:hour-12;
           }
      }

      // add padding to units if required
      minute = (minute<10)?"0" + minute:minute;
      day = (day<10)?"0" + day:day;
	  month = (month<10)? "0" + month:month;     

      // clear the screen
      dc.setColor(Gfx.COLOR_DK_BLUE, Gfx.COLOR_BLACK);
      dc.clear();

      // w,h of canvas

      dc.drawBitmap(0, 0, Ui.loadResource(Rez.Drawables.lfc_01));
      dc.drawBitmap(b_width, 0, Ui.loadResource(Rez.Drawables.lfc_02));
      dc.drawBitmap(0, b_width, Ui.loadResource(Rez.Drawables.lfc_03));
      dc.drawBitmap(b_width, b_width, Ui.loadResource(Rez.Drawables.lfc_04));      

	  dc.setColor(0x55FFFF, Gfx.COLOR_TRANSPARENT);
      dc.drawText(dw/8,dh/2-(dc.getFontHeight(Gfx.FONT_SYSTEM_NUMBER_HOT)/2),Gfx.FONT_SYSTEM_NUMBER_HOT,hour.toString(),Gfx.TEXT_JUSTIFY_CENTER);
      dc.drawText(dw-(dw/8),dh/2-(dc.getFontHeight(Gfx.FONT_SYSTEM_NUMBER_HOT)/2),Gfx.FONT_SYSTEM_NUMBER_HOT,minute.toString(),Gfx.TEXT_JUSTIFY_CENTER);
      

      dc.setColor(0xFFAA00, Gfx.COLOR_TRANSPARENT);		
      dc.drawText(dw/8,dh/2+(dc.getFontHeight(Gfx.FONT_SYSTEM_NUMBER_HOT)/2),Gfx.FONT_SYSTEM_SMALL,day_of_week.toString(),Gfx.TEXT_JUSTIFY_CENTER);
      dc.drawText(dw-(dw/8),dh/2+(dc.getFontHeight(Gfx.FONT_SYSTEM_NUMBER_HOT)/2),Gfx.FONT_SYSTEM_SMALL,day.toString(),Gfx.TEXT_JUSTIFY_CENTER);      
      dc.drawText(dw-(dw/9),dh/2-(dc.getFontHeight(Gfx.FONT_SYSTEM_NUMBER_HOT)),Gfx.FONT_SYSTEM_XTINY,battery.toString()+"%",Gfx.TEXT_JUSTIFY_CENTER);      
      //dc.drawText(dw/2+2,5,Gfx.FONT_SYSTEM_XTINY,battery.toString()+"%",Gfx.TEXT_JUSTIFY_CENTER);
      dc.drawText(dw/8,dh/2-(dc.getFontHeight(Gfx.FONT_SYSTEM_NUMBER_HOT)),Gfx.FONT_SYSTEM_XTINY,mySteps.toString(),Gfx.TEXT_JUSTIFY_CENTER);
      
      drawHands(dc, hour, minute, Sys.getClockTime().sec);
      

    }

    //! Called when this View is removed from the screen. Save the
    //! state of this View here. This includes freeing resources from
    //! memory.
    function onHide() {
    }

    // this is our animation loop callback
    function callback1() {
      // redraw the screen
      Ui.requestUpdate();
      count = count + 1;
      // timer not greater than 500ms? then let's start the timer again
      if (timer_steps < 500) {
        timer1 = new Timer.Timer();
        timer1.start(method(:callback1), timer_steps, false );
      } else {
        // timer exists? stop it
        if (timer1) {
          timer1.stop();
        }
      }
    }

    //! The user has just looked at their watch. Timers and animations may be started here.
    function onExitSleep() {
      // let's start our animation loop
      disable = false;
      timer1 = new Timer.Timer();
      timer1.start(method(:callback1), timer_steps, false );
    }

    //! Terminate any active timers and prepare for slow updates.
    function onEnterSleep() {
      disable = true;
      Ui.requestUpdate();
      // bye bye timer
      if (timer1) {
        timer1.stop();
      }
      timer_steps = timer_timeout;
    }
    
	//! Draw the watch hand
    function drawHand(dc, angle, whichHand, width, handColour)
    {
		dc.setColor(handColour, Gfx.COLOR_TRANSPARENT);		

    	var length, r1, r2, r3, r4, deflect1, deflect2;

        var centerX = dw/2;
        var centerY = dh/2;
        
        if (whichHand == 0)  //hour hand
        {        
        	length = 0.6*centerX;
	        r1 = 0.0*length;
	        r2 = 0.39*length;
	        r3 = 0.49*length;
	        r4 = 1.1*length;
	        deflect1 = 0.10*width;
	        deflect2 = 0.08*width;
        }
        else  //minute hand
        {
        	length = 1.0*centerX;
	        r1 = 0.0*length;
	        r2 = 0.37*length;
	        r3 = 0.47*length;
	        r4 = 1.2*length;
	        deflect1 = 0.10*width;
	        deflect2 = 0.08*width;
        }

		var coords = [
			[centerX + r1 * Math.sin(angle)          , centerY - r1 * Math.cos(angle)],						
			[centerX + r2 * Math.sin(angle+deflect1) , centerY - r2 * Math.cos(angle+deflect1)],
			[centerX + r3 * Math.sin(angle+deflect2) , centerY - r3 * Math.cos(angle+deflect2)],
			[centerX + r4 * Math.sin(angle)          , centerY - r4 * Math.cos(angle)],
			[centerX + r3 * Math.sin(angle-deflect2) , centerY - r3 * Math.cos(angle-deflect2)],
			[centerX + r2 * Math.sin(angle-deflect1) , centerY - r2 * Math.cos(angle-deflect1)],						
			[centerX + r1 * Math.sin(angle)          , centerY - r1 * Math.cos(angle)]
		];	

		dc.fillPolygon(coords);
		
    }

	function drawHash(dc, angle, length, width, overheadLine, handColour)
    {
		dc.setColor(handColour, Gfx.COLOR_TRANSPARENT);		

        var centerX = dw/2;
        var centerY = dh/2;

        var result = new [4];
        var cos = Math.cos(angle);
        var sin = Math.sin(angle);
        
        var coords = [ 
        	[-(width/2), 0 + overheadLine],
        	[-(width/2), -length],
        	[width/2, -length],
        	[width/2, 0 + overheadLine]
    	];

        for (var i = 0; i < 4; i += 1)
        {
            var x = (coords[i][0] * cos) - (coords[i][1] * sin);
            var y = (coords[i][0] * sin) + (coords[i][1] * cos);
            result[i] = [ centerX + x, centerY + y];
        }

        dc.fillPolygon(result);
		
    }

	function drawHands(dc, clock_hour, clock_min, clock_sec)
	{
        var hour, min, sec;

		// Draw the hour hand - convert to minutes then compute angle
        hour = ( ( ( clock_hour % 12 ) * 60 ) + clock_min ); // hour = 2*60.0;
        hour = hour / (12 * 60.0) * Math.PI * 2;
        //drawHand(dc, hour, 0, 2.0, colorHandLine);
        //drawHand(dc, hour, 0, 1.6, colorHandFill);
       	drawHash(dc, hour, dw/3, 6, 25, colorHandLine);
        drawHash(dc, hour, dw/3, 4, 25, colorHandFill);     
        
        // Draw the minute hand
        min = ( clock_min / 60.0); // min = 40/60.0;
        min = min * Math.PI * 2;
        //drawHand(dc, min, 1, 1.2, colorHandLine);
        //drawHand(dc, min, 1, 1.0, colorHandFill);
        
       	drawHash(dc, min, dw/2, 4, 25, colorHandLine);
        drawHash(dc, min, dw/2, 2, 25, colorHandFill);        

        // Draw the seconds hand (use hash graphic here)
		/*if(showSeconds)
		{
			sec = ( clock_sec / 60.0) *  Math.PI * 2;
        	drawHash(dc, sec, dw/2, 4, 25, Gfx.COLOR_DK_BLUE);
        	drawHash(dc, sec, dw/2, 2, 25, Gfx.COLOR_LT_GRAY);
        }*/

        // Draw the inner circle
        dc.setColor(colorHandFill, background_color);
        dc.fillCircle(dw/2, dh/2, 6);
        dc.setColor(background_color,background_color);
        dc.drawCircle(dw/2, dh/2, 6);
        dc.fillCircle(dw/2, dh/2, 2);
	}    
}

