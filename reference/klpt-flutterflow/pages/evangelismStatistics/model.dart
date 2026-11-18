import '/backend/schema/structs/index.dart';
import '/backend/supabase/supabase.dart';
import '/components/chart_before_loading_widget.dart';
import '/flutter_flow/flutter_flow_drop_down.dart';
import '/flutter_flow/flutter_flow_icon_button.dart';
import '/flutter_flow/flutter_flow_theme.dart';
import '/flutter_flow/flutter_flow_util.dart';
import '/flutter_flow/flutter_flow_widgets.dart';
import '/flutter_flow/form_field_controller.dart';
import 'dart:ui';
import '/custom_code/widgets/index.dart' as custom_widgets;
import '/flutter_flow/custom_functions.dart' as functions;
import '/index.dart';
import 'evangelism_statistics_widget.dart' show EvangelismStatisticsWidget;
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';

class EvangelismStatisticsModel
    extends FlutterFlowModel<EvangelismStatisticsWidget> {
  ///  Local state fields for this page.

  int localChurchVsNationalTrends = 1;

  bool? localChurchfiltersOpened;

  List<ChartDataStruct> allCategoryLocalChurch = [];
  void addToAllCategoryLocalChurch(ChartDataStruct item) =>
      allCategoryLocalChurch.add(item);
  void removeFromAllCategoryLocalChurch(ChartDataStruct item) =>
      allCategoryLocalChurch.remove(item);
  void removeAtIndexFromAllCategoryLocalChurch(int index) =>
      allCategoryLocalChurch.removeAt(index);
  void insertAtIndexInAllCategoryLocalChurch(int index, ChartDataStruct item) =>
      allCategoryLocalChurch.insert(index, item);
  void updateAllCategoryLocalChurchAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      allCategoryLocalChurch[index] = updateFn(allCategoryLocalChurch[index]);

  List<ChartDataStruct> allCategoryNationalTrends = [];
  void addToAllCategoryNationalTrends(ChartDataStruct item) =>
      allCategoryNationalTrends.add(item);
  void removeFromAllCategoryNationalTrends(ChartDataStruct item) =>
      allCategoryNationalTrends.remove(item);
  void removeAtIndexFromAllCategoryNationalTrends(int index) =>
      allCategoryNationalTrends.removeAt(index);
  void insertAtIndexInAllCategoryNationalTrends(
          int index, ChartDataStruct item) =>
      allCategoryNationalTrends.insert(index, item);
  void updateAllCategoryNationalTrendsAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      allCategoryNationalTrends[index] =
          updateFn(allCategoryNationalTrends[index]);

  bool forAllPresentations = true;

  bool? forCategory;

  int index = 0;

  bool? mainLocalchurchChartLoaded;

  int? states;

  bool? statesFilterOn;

  bool? mainNationalChartLoaded;

  List<int> commitmentIds = [];
  void addToCommitmentIds(int item) => commitmentIds.add(item);
  void removeFromCommitmentIds(int item) => commitmentIds.remove(item);
  void removeAtIndexFromCommitmentIds(int index) =>
      commitmentIds.removeAt(index);
  void insertAtIndexInCommitmentIds(int index, int item) =>
      commitmentIds.insert(index, item);
  void updateCommitmentIdsAtIndex(int index, Function(int) updateFn) =>
      commitmentIds[index] = updateFn(commitmentIds[index]);

  List<ChartDataStruct> personalLocalChurchCategory = [];
  void addToPersonalLocalChurchCategory(ChartDataStruct item) =>
      personalLocalChurchCategory.add(item);
  void removeFromPersonalLocalChurchCategory(ChartDataStruct item) =>
      personalLocalChurchCategory.remove(item);
  void removeAtIndexFromPersonalLocalChurchCategory(int index) =>
      personalLocalChurchCategory.removeAt(index);
  void insertAtIndexInPersonalLocalChurchCategory(
          int index, ChartDataStruct item) =>
      personalLocalChurchCategory.insert(index, item);
  void updatePersonalLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      personalLocalChurchCategory[index] =
          updateFn(personalLocalChurchCategory[index]);

  List<ChartDataStruct> personalLocalChurchAllPresentation = [];
  void addToPersonalLocalChurchAllPresentation(ChartDataStruct item) =>
      personalLocalChurchAllPresentation.add(item);
  void removeFromPersonalLocalChurchAllPresentation(ChartDataStruct item) =>
      personalLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromPersonalLocalChurchAllPresentation(int index) =>
      personalLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInPersonalLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      personalLocalChurchAllPresentation.insert(index, item);
  void updatePersonalLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      personalLocalChurchAllPresentation[index] =
          updateFn(personalLocalChurchAllPresentation[index]);

  bool? personalLocalChurchLoaded;

  List<ChartDataStruct> doorToDoorLocalChurchCategory = [];
  void addToDoorToDoorLocalChurchCategory(ChartDataStruct item) =>
      doorToDoorLocalChurchCategory.add(item);
  void removeFromDoorToDoorLocalChurchCategory(ChartDataStruct item) =>
      doorToDoorLocalChurchCategory.remove(item);
  void removeAtIndexFromDoorToDoorLocalChurchCategory(int index) =>
      doorToDoorLocalChurchCategory.removeAt(index);
  void insertAtIndexInDoorToDoorLocalChurchCategory(
          int index, ChartDataStruct item) =>
      doorToDoorLocalChurchCategory.insert(index, item);
  void updateDoorToDoorLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      doorToDoorLocalChurchCategory[index] =
          updateFn(doorToDoorLocalChurchCategory[index]);

  List<ChartDataStruct> doorToDoorLocalChurchAllPresentations = [];
  void addToDoorToDoorLocalChurchAllPresentations(ChartDataStruct item) =>
      doorToDoorLocalChurchAllPresentations.add(item);
  void removeFromDoorToDoorLocalChurchAllPresentations(ChartDataStruct item) =>
      doorToDoorLocalChurchAllPresentations.remove(item);
  void removeAtIndexFromDoorToDoorLocalChurchAllPresentations(int index) =>
      doorToDoorLocalChurchAllPresentations.removeAt(index);
  void insertAtIndexInDoorToDoorLocalChurchAllPresentations(
          int index, ChartDataStruct item) =>
      doorToDoorLocalChurchAllPresentations.insert(index, item);
  void updateDoorToDoorLocalChurchAllPresentationsAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      doorToDoorLocalChurchAllPresentations[index] =
          updateFn(doorToDoorLocalChurchAllPresentations[index]);

  bool? doorToDoorLocalChurchLoaded;

  List<ChartDataStruct> streetLocalChurchCategory = [];
  void addToStreetLocalChurchCategory(ChartDataStruct item) =>
      streetLocalChurchCategory.add(item);
  void removeFromStreetLocalChurchCategory(ChartDataStruct item) =>
      streetLocalChurchCategory.remove(item);
  void removeAtIndexFromStreetLocalChurchCategory(int index) =>
      streetLocalChurchCategory.removeAt(index);
  void insertAtIndexInStreetLocalChurchCategory(
          int index, ChartDataStruct item) =>
      streetLocalChurchCategory.insert(index, item);
  void updateStreetLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      streetLocalChurchCategory[index] =
          updateFn(streetLocalChurchCategory[index]);

  List<ChartDataStruct> streetLocalChurchAllPresentation = [];
  void addToStreetLocalChurchAllPresentation(ChartDataStruct item) =>
      streetLocalChurchAllPresentation.add(item);
  void removeFromStreetLocalChurchAllPresentation(ChartDataStruct item) =>
      streetLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromStreetLocalChurchAllPresentation(int index) =>
      streetLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInStreetLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      streetLocalChurchAllPresentation.insert(index, item);
  void updateStreetLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      streetLocalChurchAllPresentation[index] =
          updateFn(streetLocalChurchAllPresentation[index]);

  bool? streetLocalChurchLoaded;

  List<ChartDataStruct> maasscrusadeLocalChurchCategory = [];
  void addToMaasscrusadeLocalChurchCategory(ChartDataStruct item) =>
      maasscrusadeLocalChurchCategory.add(item);
  void removeFromMaasscrusadeLocalChurchCategory(ChartDataStruct item) =>
      maasscrusadeLocalChurchCategory.remove(item);
  void removeAtIndexFromMaasscrusadeLocalChurchCategory(int index) =>
      maasscrusadeLocalChurchCategory.removeAt(index);
  void insertAtIndexInMaasscrusadeLocalChurchCategory(
          int index, ChartDataStruct item) =>
      maasscrusadeLocalChurchCategory.insert(index, item);
  void updateMaasscrusadeLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      maasscrusadeLocalChurchCategory[index] =
          updateFn(maasscrusadeLocalChurchCategory[index]);

  List<ChartDataStruct> maasscrusadeLocalChurchAllPresentation = [];
  void addToMaasscrusadeLocalChurchAllPresentation(ChartDataStruct item) =>
      maasscrusadeLocalChurchAllPresentation.add(item);
  void removeFromMaasscrusadeLocalChurchAllPresentation(ChartDataStruct item) =>
      maasscrusadeLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromMaasscrusadeLocalChurchAllPresentation(int index) =>
      maasscrusadeLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInMaasscrusadeLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      maasscrusadeLocalChurchAllPresentation.insert(index, item);
  void updateMaasscrusadeLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      maasscrusadeLocalChurchAllPresentation[index] =
          updateFn(maasscrusadeLocalChurchAllPresentation[index]);

  bool? masscrusadeLocalChurchLoaded;

  List<ChartDataStruct> mediaLocalChurchCategory = [];
  void addToMediaLocalChurchCategory(ChartDataStruct item) =>
      mediaLocalChurchCategory.add(item);
  void removeFromMediaLocalChurchCategory(ChartDataStruct item) =>
      mediaLocalChurchCategory.remove(item);
  void removeAtIndexFromMediaLocalChurchCategory(int index) =>
      mediaLocalChurchCategory.removeAt(index);
  void insertAtIndexInMediaLocalChurchCategory(
          int index, ChartDataStruct item) =>
      mediaLocalChurchCategory.insert(index, item);
  void updateMediaLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      mediaLocalChurchCategory[index] =
          updateFn(mediaLocalChurchCategory[index]);

  List<ChartDataStruct> mediaLocalChurchAllPresentation = [];
  void addToMediaLocalChurchAllPresentation(ChartDataStruct item) =>
      mediaLocalChurchAllPresentation.add(item);
  void removeFromMediaLocalChurchAllPresentation(ChartDataStruct item) =>
      mediaLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromMediaLocalChurchAllPresentation(int index) =>
      mediaLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInMediaLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      mediaLocalChurchAllPresentation.insert(index, item);
  void updateMediaLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      mediaLocalChurchAllPresentation[index] =
          updateFn(mediaLocalChurchAllPresentation[index]);

  bool? mediaLocalChurchLoaded;

  List<ChartDataStruct> visitorsLocalChurchCategory = [];
  void addToVisitorsLocalChurchCategory(ChartDataStruct item) =>
      visitorsLocalChurchCategory.add(item);
  void removeFromVisitorsLocalChurchCategory(ChartDataStruct item) =>
      visitorsLocalChurchCategory.remove(item);
  void removeAtIndexFromVisitorsLocalChurchCategory(int index) =>
      visitorsLocalChurchCategory.removeAt(index);
  void insertAtIndexInVisitorsLocalChurchCategory(
          int index, ChartDataStruct item) =>
      visitorsLocalChurchCategory.insert(index, item);
  void updateVisitorsLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      visitorsLocalChurchCategory[index] =
          updateFn(visitorsLocalChurchCategory[index]);

  List<ChartDataStruct> visitorsLocalChurchAllPresentation = [];
  void addToVisitorsLocalChurchAllPresentation(ChartDataStruct item) =>
      visitorsLocalChurchAllPresentation.add(item);
  void removeFromVisitorsLocalChurchAllPresentation(ChartDataStruct item) =>
      visitorsLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromVisitorsLocalChurchAllPresentation(int index) =>
      visitorsLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInVisitorsLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      visitorsLocalChurchAllPresentation.insert(index, item);
  void updateVisitorsLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      visitorsLocalChurchAllPresentation[index] =
          updateFn(visitorsLocalChurchAllPresentation[index]);

  bool? visitorsLocalChurchLoaded;

  List<ChartDataStruct> communityLocalChurchCategory = [];
  void addToCommunityLocalChurchCategory(ChartDataStruct item) =>
      communityLocalChurchCategory.add(item);
  void removeFromCommunityLocalChurchCategory(ChartDataStruct item) =>
      communityLocalChurchCategory.remove(item);
  void removeAtIndexFromCommunityLocalChurchCategory(int index) =>
      communityLocalChurchCategory.removeAt(index);
  void insertAtIndexInCommunityLocalChurchCategory(
          int index, ChartDataStruct item) =>
      communityLocalChurchCategory.insert(index, item);
  void updateCommunityLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      communityLocalChurchCategory[index] =
          updateFn(communityLocalChurchCategory[index]);

  List<ChartDataStruct> communityLocalChurchAllPresentation = [];
  void addToCommunityLocalChurchAllPresentation(ChartDataStruct item) =>
      communityLocalChurchAllPresentation.add(item);
  void removeFromCommunityLocalChurchAllPresentation(ChartDataStruct item) =>
      communityLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromCommunityLocalChurchAllPresentation(int index) =>
      communityLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInCommunityLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      communityLocalChurchAllPresentation.insert(index, item);
  void updateCommunityLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      communityLocalChurchAllPresentation[index] =
          updateFn(communityLocalChurchAllPresentation[index]);

  bool? communityLocalchurchLoaded;

  List<ChartDataStruct> youthLocalChurchCategory = [];
  void addToYouthLocalChurchCategory(ChartDataStruct item) =>
      youthLocalChurchCategory.add(item);
  void removeFromYouthLocalChurchCategory(ChartDataStruct item) =>
      youthLocalChurchCategory.remove(item);
  void removeAtIndexFromYouthLocalChurchCategory(int index) =>
      youthLocalChurchCategory.removeAt(index);
  void insertAtIndexInYouthLocalChurchCategory(
          int index, ChartDataStruct item) =>
      youthLocalChurchCategory.insert(index, item);
  void updateYouthLocalChurchCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      youthLocalChurchCategory[index] =
          updateFn(youthLocalChurchCategory[index]);

  List<ChartDataStruct> youthLocalChurchAllPresentation = [];
  void addToYouthLocalChurchAllPresentation(ChartDataStruct item) =>
      youthLocalChurchAllPresentation.add(item);
  void removeFromYouthLocalChurchAllPresentation(ChartDataStruct item) =>
      youthLocalChurchAllPresentation.remove(item);
  void removeAtIndexFromYouthLocalChurchAllPresentation(int index) =>
      youthLocalChurchAllPresentation.removeAt(index);
  void insertAtIndexInYouthLocalChurchAllPresentation(
          int index, ChartDataStruct item) =>
      youthLocalChurchAllPresentation.insert(index, item);
  void updateYouthLocalChurchAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      youthLocalChurchAllPresentation[index] =
          updateFn(youthLocalChurchAllPresentation[index]);

  bool? youthLocalChurchLoaded;

  int? gospelPresentations;

  int? programmes;

  List<ChartDataStruct> personalNationalCategory = [];
  void addToPersonalNationalCategory(ChartDataStruct item) =>
      personalNationalCategory.add(item);
  void removeFromPersonalNationalCategory(ChartDataStruct item) =>
      personalNationalCategory.remove(item);
  void removeAtIndexFromPersonalNationalCategory(int index) =>
      personalNationalCategory.removeAt(index);
  void insertAtIndexInPersonalNationalCategory(
          int index, ChartDataStruct item) =>
      personalNationalCategory.insert(index, item);
  void updatePersonalNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      personalNationalCategory[index] =
          updateFn(personalNationalCategory[index]);

  List<ChartDataStruct> personalNationalAllPresentation = [];
  void addToPersonalNationalAllPresentation(ChartDataStruct item) =>
      personalNationalAllPresentation.add(item);
  void removeFromPersonalNationalAllPresentation(ChartDataStruct item) =>
      personalNationalAllPresentation.remove(item);
  void removeAtIndexFromPersonalNationalAllPresentation(int index) =>
      personalNationalAllPresentation.removeAt(index);
  void insertAtIndexInPersonalNationalAllPresentation(
          int index, ChartDataStruct item) =>
      personalNationalAllPresentation.insert(index, item);
  void updatePersonalNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      personalNationalAllPresentation[index] =
          updateFn(personalNationalAllPresentation[index]);

  bool? personalNationalLoaded;

  List<ChartDataStruct> doorToDoorNationalCategory = [];
  void addToDoorToDoorNationalCategory(ChartDataStruct item) =>
      doorToDoorNationalCategory.add(item);
  void removeFromDoorToDoorNationalCategory(ChartDataStruct item) =>
      doorToDoorNationalCategory.remove(item);
  void removeAtIndexFromDoorToDoorNationalCategory(int index) =>
      doorToDoorNationalCategory.removeAt(index);
  void insertAtIndexInDoorToDoorNationalCategory(
          int index, ChartDataStruct item) =>
      doorToDoorNationalCategory.insert(index, item);
  void updateDoorToDoorNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      doorToDoorNationalCategory[index] =
          updateFn(doorToDoorNationalCategory[index]);

  List<ChartDataStruct> doorToDoorNationalAllPresentation = [];
  void addToDoorToDoorNationalAllPresentation(ChartDataStruct item) =>
      doorToDoorNationalAllPresentation.add(item);
  void removeFromDoorToDoorNationalAllPresentation(ChartDataStruct item) =>
      doorToDoorNationalAllPresentation.remove(item);
  void removeAtIndexFromDoorToDoorNationalAllPresentation(int index) =>
      doorToDoorNationalAllPresentation.removeAt(index);
  void insertAtIndexInDoorToDoorNationalAllPresentation(
          int index, ChartDataStruct item) =>
      doorToDoorNationalAllPresentation.insert(index, item);
  void updateDoorToDoorNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      doorToDoorNationalAllPresentation[index] =
          updateFn(doorToDoorNationalAllPresentation[index]);

  bool? doorToDoorNationalLoaded;

  List<ChartDataStruct> streetNationalCategory = [];
  void addToStreetNationalCategory(ChartDataStruct item) =>
      streetNationalCategory.add(item);
  void removeFromStreetNationalCategory(ChartDataStruct item) =>
      streetNationalCategory.remove(item);
  void removeAtIndexFromStreetNationalCategory(int index) =>
      streetNationalCategory.removeAt(index);
  void insertAtIndexInStreetNationalCategory(int index, ChartDataStruct item) =>
      streetNationalCategory.insert(index, item);
  void updateStreetNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      streetNationalCategory[index] = updateFn(streetNationalCategory[index]);

  List<ChartDataStruct> streetNationalAllPresentation = [];
  void addToStreetNationalAllPresentation(ChartDataStruct item) =>
      streetNationalAllPresentation.add(item);
  void removeFromStreetNationalAllPresentation(ChartDataStruct item) =>
      streetNationalAllPresentation.remove(item);
  void removeAtIndexFromStreetNationalAllPresentation(int index) =>
      streetNationalAllPresentation.removeAt(index);
  void insertAtIndexInStreetNationalAllPresentation(
          int index, ChartDataStruct item) =>
      streetNationalAllPresentation.insert(index, item);
  void updateStreetNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      streetNationalAllPresentation[index] =
          updateFn(streetNationalAllPresentation[index]);

  bool? streetNationalLoaded;

  List<ChartDataStruct> massscrusadeNationalCategory = [];
  void addToMassscrusadeNationalCategory(ChartDataStruct item) =>
      massscrusadeNationalCategory.add(item);
  void removeFromMassscrusadeNationalCategory(ChartDataStruct item) =>
      massscrusadeNationalCategory.remove(item);
  void removeAtIndexFromMassscrusadeNationalCategory(int index) =>
      massscrusadeNationalCategory.removeAt(index);
  void insertAtIndexInMassscrusadeNationalCategory(
          int index, ChartDataStruct item) =>
      massscrusadeNationalCategory.insert(index, item);
  void updateMassscrusadeNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      massscrusadeNationalCategory[index] =
          updateFn(massscrusadeNationalCategory[index]);

  List<ChartDataStruct> massscrusadeNationalAllPresentation = [];
  void addToMassscrusadeNationalAllPresentation(ChartDataStruct item) =>
      massscrusadeNationalAllPresentation.add(item);
  void removeFromMassscrusadeNationalAllPresentation(ChartDataStruct item) =>
      massscrusadeNationalAllPresentation.remove(item);
  void removeAtIndexFromMassscrusadeNationalAllPresentation(int index) =>
      massscrusadeNationalAllPresentation.removeAt(index);
  void insertAtIndexInMassscrusadeNationalAllPresentation(
          int index, ChartDataStruct item) =>
      massscrusadeNationalAllPresentation.insert(index, item);
  void updateMassscrusadeNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      massscrusadeNationalAllPresentation[index] =
          updateFn(massscrusadeNationalAllPresentation[index]);

  bool? mascrusadeNationalLoaded;

  List<ChartDataStruct> mediaNationalCategory = [];
  void addToMediaNationalCategory(ChartDataStruct item) =>
      mediaNationalCategory.add(item);
  void removeFromMediaNationalCategory(ChartDataStruct item) =>
      mediaNationalCategory.remove(item);
  void removeAtIndexFromMediaNationalCategory(int index) =>
      mediaNationalCategory.removeAt(index);
  void insertAtIndexInMediaNationalCategory(int index, ChartDataStruct item) =>
      mediaNationalCategory.insert(index, item);
  void updateMediaNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      mediaNationalCategory[index] = updateFn(mediaNationalCategory[index]);

  List<ChartDataStruct> mediaNationalAllPresentation = [];
  void addToMediaNationalAllPresentation(ChartDataStruct item) =>
      mediaNationalAllPresentation.add(item);
  void removeFromMediaNationalAllPresentation(ChartDataStruct item) =>
      mediaNationalAllPresentation.remove(item);
  void removeAtIndexFromMediaNationalAllPresentation(int index) =>
      mediaNationalAllPresentation.removeAt(index);
  void insertAtIndexInMediaNationalAllPresentation(
          int index, ChartDataStruct item) =>
      mediaNationalAllPresentation.insert(index, item);
  void updateMediaNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      mediaNationalAllPresentation[index] =
          updateFn(mediaNationalAllPresentation[index]);

  bool? mediaNationalLoaded;

  List<ChartDataStruct> visitorNationalCategory = [];
  void addToVisitorNationalCategory(ChartDataStruct item) =>
      visitorNationalCategory.add(item);
  void removeFromVisitorNationalCategory(ChartDataStruct item) =>
      visitorNationalCategory.remove(item);
  void removeAtIndexFromVisitorNationalCategory(int index) =>
      visitorNationalCategory.removeAt(index);
  void insertAtIndexInVisitorNationalCategory(
          int index, ChartDataStruct item) =>
      visitorNationalCategory.insert(index, item);
  void updateVisitorNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      visitorNationalCategory[index] = updateFn(visitorNationalCategory[index]);

  List<ChartDataStruct> visitorNationalAllPresentation = [];
  void addToVisitorNationalAllPresentation(ChartDataStruct item) =>
      visitorNationalAllPresentation.add(item);
  void removeFromVisitorNationalAllPresentation(ChartDataStruct item) =>
      visitorNationalAllPresentation.remove(item);
  void removeAtIndexFromVisitorNationalAllPresentation(int index) =>
      visitorNationalAllPresentation.removeAt(index);
  void insertAtIndexInVisitorNationalAllPresentation(
          int index, ChartDataStruct item) =>
      visitorNationalAllPresentation.insert(index, item);
  void updateVisitorNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      visitorNationalAllPresentation[index] =
          updateFn(visitorNationalAllPresentation[index]);

  bool? visitorNationalLoaded;

  List<ChartDataStruct> communityNationalCategory = [];
  void addToCommunityNationalCategory(ChartDataStruct item) =>
      communityNationalCategory.add(item);
  void removeFromCommunityNationalCategory(ChartDataStruct item) =>
      communityNationalCategory.remove(item);
  void removeAtIndexFromCommunityNationalCategory(int index) =>
      communityNationalCategory.removeAt(index);
  void insertAtIndexInCommunityNationalCategory(
          int index, ChartDataStruct item) =>
      communityNationalCategory.insert(index, item);
  void updateCommunityNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      communityNationalCategory[index] =
          updateFn(communityNationalCategory[index]);

  List<ChartDataStruct> communityNationalAllPresentation = [];
  void addToCommunityNationalAllPresentation(ChartDataStruct item) =>
      communityNationalAllPresentation.add(item);
  void removeFromCommunityNationalAllPresentation(ChartDataStruct item) =>
      communityNationalAllPresentation.remove(item);
  void removeAtIndexFromCommunityNationalAllPresentation(int index) =>
      communityNationalAllPresentation.removeAt(index);
  void insertAtIndexInCommunityNationalAllPresentation(
          int index, ChartDataStruct item) =>
      communityNationalAllPresentation.insert(index, item);
  void updateCommunityNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      communityNationalAllPresentation[index] =
          updateFn(communityNationalAllPresentation[index]);

  bool? communityNationalLoaded;

  List<ChartDataStruct> youthNationalCategory = [];
  void addToYouthNationalCategory(ChartDataStruct item) =>
      youthNationalCategory.add(item);
  void removeFromYouthNationalCategory(ChartDataStruct item) =>
      youthNationalCategory.remove(item);
  void removeAtIndexFromYouthNationalCategory(int index) =>
      youthNationalCategory.removeAt(index);
  void insertAtIndexInYouthNationalCategory(int index, ChartDataStruct item) =>
      youthNationalCategory.insert(index, item);
  void updateYouthNationalCategoryAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      youthNationalCategory[index] = updateFn(youthNationalCategory[index]);

  List<ChartDataStruct> youthNationalAllPresentation = [];
  void addToYouthNationalAllPresentation(ChartDataStruct item) =>
      youthNationalAllPresentation.add(item);
  void removeFromYouthNationalAllPresentation(ChartDataStruct item) =>
      youthNationalAllPresentation.remove(item);
  void removeAtIndexFromYouthNationalAllPresentation(int index) =>
      youthNationalAllPresentation.removeAt(index);
  void insertAtIndexInYouthNationalAllPresentation(
          int index, ChartDataStruct item) =>
      youthNationalAllPresentation.insert(index, item);
  void updateYouthNationalAllPresentationAtIndex(
          int index, Function(ChartDataStruct) updateFn) =>
      youthNationalAllPresentation[index] =
          updateFn(youthNationalAllPresentation[index]);

  bool? youthNationalLoaded;

  ///  State fields for stateful widgets in this page.

  // State field(s) for TabBar widget.
  TabController? tabBarController1;
  int get tabBarCurrentIndex1 =>
      tabBarController1 != null ? tabBarController1!.index : 0;
  int get tabBarPreviousIndex1 =>
      tabBarController1 != null ? tabBarController1!.previousIndex : 0;

  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel1;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel2;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel3;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel4;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel5;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel6;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel7;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel8;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel9;
  // State field(s) for statesFilters widget.
  String? statesFiltersValue;
  FormFieldController<String>? statesFiltersValueController;
  // State field(s) for TabBar widget.
  TabController? tabBarController2;
  int get tabBarCurrentIndex2 =>
      tabBarController2 != null ? tabBarController2!.index : 0;
  int get tabBarPreviousIndex2 =>
      tabBarController2 != null ? tabBarController2!.previousIndex : 0;

  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel10;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel11;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel12;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel13;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel14;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel15;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel16;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel17;
  // Model for chartBeforeLoading component.
  late ChartBeforeLoadingModel chartBeforeLoadingModel18;

  @override
  void initState(BuildContext context) {
    chartBeforeLoadingModel1 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel2 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel3 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel4 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel5 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel6 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel7 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel8 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel9 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel10 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel11 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel12 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel13 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel14 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel15 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel16 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel17 =
        createModel(context, () => ChartBeforeLoadingModel());
    chartBeforeLoadingModel18 =
        createModel(context, () => ChartBeforeLoadingModel());
  }

  @override
  void dispose() {
    tabBarController1?.dispose();
    chartBeforeLoadingModel1.dispose();
    chartBeforeLoadingModel2.dispose();
    chartBeforeLoadingModel3.dispose();
    chartBeforeLoadingModel4.dispose();
    chartBeforeLoadingModel5.dispose();
    chartBeforeLoadingModel6.dispose();
    chartBeforeLoadingModel7.dispose();
    chartBeforeLoadingModel8.dispose();
    chartBeforeLoadingModel9.dispose();
    tabBarController2?.dispose();
    chartBeforeLoadingModel10.dispose();
    chartBeforeLoadingModel11.dispose();
    chartBeforeLoadingModel12.dispose();
    chartBeforeLoadingModel13.dispose();
    chartBeforeLoadingModel14.dispose();
    chartBeforeLoadingModel15.dispose();
    chartBeforeLoadingModel16.dispose();
    chartBeforeLoadingModel17.dispose();
    chartBeforeLoadingModel18.dispose();
  }
}
