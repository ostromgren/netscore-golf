import Toybox.Lang;

class ScoreCalculator {

    public static function roundToNearest(value as Number, denominator as Number) as Number {
        if (denominator <= 0) {
            throw new Lang.InvalidValueException("Rounding denominator must be positive");
        }
        var absoluteValue = (value < 0) ? 0 - value : value;
        var rounded = absoluteValue / denominator;
        if ((absoluteValue % denominator) * 2 >= denominator) {
            rounded += 1;
        }
        return (value < 0) ? 0 - rounded : rounded;
    }

    public static function calculateCourseHandicap(
        handicapIndexTenths as Number,
        slopeTenths as Number,
        courseRatingTenths as Number,
        par as Number
    ) as Number {
        if (handicapIndexTenths < -540 || handicapIndexTenths > 540 ||
            slopeTenths < 550 || slopeTenths > 1550 ||
            courseRatingTenths < 250 || courseRatingTenths > 1800 ||
            par < 27 || par > 90) {
            throw new Lang.InvalidValueException("Invalid course handicap inputs");
        }

        var numerator =
            handicapIndexTenths * slopeTenths +
            (courseRatingTenths - par * 10) * 1130;
        return roundToNearest(numerator, 11300);
    }

    public static function calculateNineHoleCourseHandicap(
        handicapIndexTenths as Number,
        slopeTenths as Number,
        courseRatingTenths as Number,
        par as Number
    ) as Number {
        if (handicapIndexTenths < -540 || handicapIndexTenths > 540 ||
            slopeTenths < 550 || slopeTenths > 1550 ||
            courseRatingTenths < 250 || courseRatingTenths > 550 ||
            par < 27 || par > 45) {
            throw new Lang.InvalidValueException("Invalid 9-hole course handicap inputs");
        }

        var numerator =
            handicapIndexTenths * slopeTenths +
            (courseRatingTenths - par * 10) * 2260;
        return roundToNearest(numerator, 22600);
    }

    public static function getStrokesOnHole(handicap as Number, hcpIndex as Number, totalHoles as Number) as Number {
        if ((totalHoles != 9 && totalHoles != 18) || handicap < -150 || handicap > 150 ||
            hcpIndex < 1 || hcpIndex > totalHoles) {
            throw new Lang.InvalidValueException("Invalid handicap, hole index, or hole count");
        }

        var absoluteHandicap = (handicap < 0) ? -handicap : handicap;
        var baseStrokes = absoluteHandicap / totalHoles;
        var remainder = absoluteHandicap % totalHoles;
        if (handicap < 0) {
            return 0 - baseStrokes - ((hcpIndex > totalHoles - remainder) ? 1 : 0);
        }
        return baseStrokes + ((hcpIndex <= remainder) ? 1 : 0);
    }

    public static function calculateStablefordPoints(par as Number, grossStrokes as Number, strokesReceived as Number) as Number {
        var points = (par + 2) - (grossStrokes - strokesReceived);
        return (points < 0) ? 0 : points;
    }

    public static function calculateTotalScore(holesData as Array, strokesArray as Array, playingHandicap as Number) as Number {
        var totals = calculateRoundTotals(holesData, strokesArray, playingHandicap);
        return totals["points"] as Number;
    }

    public static function calculateRoundTotals(holesData as Array, strokesArray as Array, playingHandicap as Number) as Dictionary {
        return calculateRoundTotalsWithHandicapHoles(
            holesData,
            strokesArray,
            playingHandicap,
            18
        );
    }

    public static function calculateRoundTotalsWithHandicapHoles(
        holesData as Array,
        strokesArray as Array,
        playingHandicap as Number,
        handicapHoles as Number
    ) as Dictionary {
        var totalHoles = holesData.size();
        if ((totalHoles != 9 && totalHoles != 18) ||
            strokesArray.size() != totalHoles || playingHandicap < -150 ||
            playingHandicap > 150 ||
            (handicapHoles != 9 && handicapHoles != 18) ||
            (totalHoles == 18 && handicapHoles != 18)) {
            throw new Lang.InvalidValueException("Round data must contain 9 or 18 holes and matching scores");
        }

        var totalPoints = 0;
        var totalGrossStrokes = 0;
        var totalNetStrokes = 0;
        for (var i = 0; i < totalHoles; i++) {
            var hole = holesData[i] as Dictionary;
            var par = hole["par"] as Number;
            var strokeRankValue = hole["strokeRank"];
            var strokeRank = (strokeRankValue instanceof Number) ?
                strokeRankValue as Number : hole["hcp"] as Number;
            var gross = strokesArray[i] as Number;
            var received = getStrokesOnHole(playingHandicap, strokeRank, handicapHoles);
            totalGrossStrokes += gross;
            totalNetStrokes += gross - received;
            totalPoints += calculateStablefordPoints(par, gross, received);
        }

        return {
            "gross" => totalGrossStrokes,
            "net" => totalNetStrokes,
            "points" => totalPoints
        };
    }

}
